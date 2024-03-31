Shader "Hidden/LcL/ToonPost"
{
    HLSLINCLUDE
    #pragma exclude_renderers gles
    #pragma multi_compile_local_fragment _ _DISTORTION
    #pragma multi_compile_local_fragment _ _CHROMATIC_ABERRATION
    #pragma multi_compile_local_fragment _ _BLOOM_LQ _BLOOM_HQ _BLOOM_LQ_DIRT _BLOOM_HQ_DIRT
    #pragma multi_compile_local_fragment _ _HDR_GRADING _TONEMAP_ACES _TONEMAP_NEUTRAL
    #pragma multi_compile_local_fragment _ _FILM_GRAIN
    #pragma multi_compile_local_fragment _ _DITHERING
    #pragma multi_compile_local_fragment _ _GAMMA_20 _LINEAR_TO_SRGB_CONVERSION
    #pragma multi_compile_local_fragment _ _USE_FAST_SRGB_LINEAR_CONVERSION
    #pragma multi_compile _ _USE_DRAW_PROCEDURAL

    #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
    #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Filtering.hlsl"
    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
    #include "Packages/com.unity.render-pipelines.universal/Shaders/PostProcessing/Common.hlsl"
    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Debug/DebuggingFullscreen.hlsl"


    // float _BloomIntensity 0.00
    // float4 _EnableEffect0  0.00, 0.00, 0.00, 0.00
    // float _LightenIntensity 0.00
    // float3 _Lut2DTexParam  0.00098, 0.03125, 31.00
    // float4 _Vignette_Params1 0.00, 0.00, 0.00, 1.00
    // float4 _Vignette_Params2 0.50, 0.50009, 0.00091, 0.00065


    // Hardcoded dependencies to reduce the number of variants
    #if _BLOOM_LQ || _BLOOM_HQ || _BLOOM_LQ_DIRT || _BLOOM_HQ_DIRT
        #define BLOOM
        #if _BLOOM_LQ_DIRT || _BLOOM_HQ_DIRT
            #define BLOOM_DIRT
        #endif
    #endif

    TEXTURE2D_X(_SourceTex);
    TEXTURE2D_X(_Bloom_Texture);
    TEXTURE2D(_LensDirt_Texture);
    TEXTURE2D(_Grain_Texture);
    TEXTURE2D(_InternalLut);
    TEXTURE2D(_UserLut);
    TEXTURE2D(_BlueNoise_Texture);

    float _BloomIntensity;
    float4 _EnableEffect0;
    float _LightenIntensity;
    float3 _Lut2DTexParam;

    float4 _Lut_Params;
    float4 _UserLut_Params;
    float4 _Bloom_Params;
    float _Bloom_RGBM;
    float4 _LensDirt_Params;
    float _LensDirt_Intensity;
    float4 _Distortion_Params1;
    float4 _Distortion_Params2;
    float _Chroma_Params;
    half4 _Vignette_Params1;
    float4 _Vignette_Params2;
    float2 _Grain_Params;
    float4 _Grain_TilingParams;
    float4 _Bloom_Texture_TexelSize;
    float4 _Dithering_Params;

    #define DistCenter              _Distortion_Params1.xy
    #define DistAxis                _Distortion_Params1.zw
    #define DistTheta               _Distortion_Params2.x
    #define DistSigma               _Distortion_Params2.y
    #define DistScale               _Distortion_Params2.z
    #define DistIntensity           _Distortion_Params2.w

    #define ChromaAmount            _Chroma_Params.x

    #define BloomIntensity          _Bloom_Params.x
    #define BloomTint _Bloom_Params.yzw
    #define BloomRGBM               _Bloom_RGBM.x
    #define LensDirtScale           _LensDirt_Params.xy
    #define LensDirtOffset          _LensDirt_Params.zw
    #define LensDirtIntensity       _LensDirt_Intensity.x

    #define VignetteColor           _Vignette_Params1.xyz
    #define VignetteCenter          _Vignette_Params2.xy
    #define VignetteIntensity       _Vignette_Params2.z
    #define VignetteSmoothness      _Vignette_Params2.w
    #define VignetteRoundness       _Vignette_Params1.w

    #define LutParams               _Lut_Params.xyz
    #define PostExposure            _Lut_Params.w
    #define UserLutParams           _UserLut_Params.xyz
    #define UserLutContribution     _UserLut_Params.w

    #define GrainIntensity          _Grain_Params.x
    #define GrainResponse           _Grain_Params.y
    #define GrainScale              _Grain_TilingParams.xy
    #define GrainOffset             _Grain_TilingParams.zw

    #define DitheringScale          _Dithering_Params.xy
    #define DitheringOffset         _Dithering_Params.zw

    half3 ApplyVignetteToon(float2 uv, float2 center, float intensity, float roundness, float smoothness, half3 color)
    {
        center = UnityStereoTransformScreenSpaceTex(center);
        float2 dist = abs(uv - center) * intensity;

        dist.x *= roundness;
        float vfactor = pow(saturate(1.0 - dot(dist, dist)), smoothness);
        return lerp(color, (1.0).xxx, vfactor);
    }

    float3 ComputeGrainNoise(float2 fragCoord, float3 originalColor)
    {
        float3x2 offsets = float3x2(float2(0, 0), float2(2.0829999, 4.8670001), float2(4.1659999, 9.7340002));

        float3 grainNoise;

        UNITY_UNROLL
        for (int i = 0; i < 3; ++i)
        {
            float value = dot(fragCoord + offsets[i], float2(0.067110561, 0.0058371499));
            value = frac(value);
            value = frac(value * 52.982918);
            value = floor(frac(value * 5.0) - 2.0);
            grainNoise[i] = value * 0.0039215689 + originalColor[i];
        }

        return grainNoise;
    }

    half4 Frag(Varyings input) : SV_Target
    {
        float4 gl_FragCoord = input.positionCS;

        UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);

        float2 uv = UnityStereoTransformScreenSpaceTex(input.uv);
        float2 uvDistorted = uv;
        float4 sourceTex = SAMPLE_TEXTURE2D(_SourceTex, sampler_LinearClamp, uv);

        float3 color = max(sourceTex.xyz, 0.0);


        half4 bloom = SAMPLE_TEXTURE2D(_Bloom_Texture, sampler_LinearClamp, uv);
        color = bloom.xyz * BloomIntensity + color;


        // half4 lensFlare = SAMPLE_TEXTURE2D(_LensFlareTex, sampler_LinearClamp, uv);
        half4 lensFlare = float4(0, 0, 0, 0);

        sourceTex = sourceTex + lensFlare;

        if (0.0 < _LightenIntensity)
        {
            // half4 lighten = SAMPLE_TEXTURE2D(_LightenTex, sampler_LinearClamp, uv);
            half4 lighten = 0;
            lighten = lighten * _LightenIntensity;
            color = max(color, lighten.xyz);
        }

        if (_EnableEffect0.y != 0)
        {
            float3 vignette = ApplyVignetteToon(uv, VignetteCenter, VignetteIntensity, VignetteRoundness, VignetteSmoothness, VignetteColor);
            float3 grainNoise = ComputeGrainNoise(gl_FragCoord.xy, vignette);

            color = grainNoise * color;
        }


        //Lut2D
        color = color * 5.555 + 0.047995999;
        color = log2(color);
        color = color * 0.073499784 + 0.38603601;
        color = saturate(color);


        float3 lutTemp = color * _Lut2DTexParam.zzz;
        lutTemp.x = floor(lutTemp.x);

        float4 u_xlat1;
        u_xlat1.xy = (_Lut2DTexParam.xy * 0.5);
        u_xlat1.yz = ((lutTemp.yz * _Lut2DTexParam.xy) + u_xlat1.xy);
        u_xlat1.x = ((lutTemp.x * _Lut2DTexParam.y) + u_xlat1.y);

        float3 lut0 = SAMPLE_TEXTURE2D_LOD(_InternalLut, sampler_LinearClamp, uv, 0);


        u_xlat1.xy = u_xlat1.xz + float2(0, _Lut2DTexParam.y);

        float3 lut1 = SAMPLE_TEXTURE2D_LOD(_InternalLut, sampler_LinearClamp, u_xlat1.xy, 0);
        float lutLerp = color.x * _Lut2DTexParam.z - lutTemp.x;

        float3 lut = lerp(lut0, lut1, lutLerp);






        int3 u_xlati1, u_xlati4;
        uint3 lessThanZero = (lut.xyz < float3(0.0, 0.0, 0.0)) ? uint3(4294967295u, 4294967295u, 4294967295u) : uint3(0, 0, 0);
        uint3 greaterThanZero = (lut.xyz > float3(0.0, 0.0, 0.0)) ? uint3(4294967295u, 4294967295u, 4294967295u) : uint3(0, 0, 0);
        u_xlati1 = int3(lessThanZero) - int3(greaterThanZero);


        float3 u_xlat16_2 = float3(u_xlati1.xyz);

        float3 u_xlat16_3, u_xlat16_5;
        bool3 u_xlatb0;

        u_xlat16_3 = abs(lut.xyz) * 12.92;

        // u_xlat16_5 = log2(abs(lut.xyz));
        // u_xlat16_5 *= 0.41666666;
        // u_xlat16_5 = exp2(u_xlat16_5);
        u_xlat16_5 = pow(abs(lut.xyz), 0.41666666);

        u_xlat16_5 = u_xlat16_5 * 1.0549999 + - 0.055;

        u_xlat16_3 = lut.xyz >= float3(0.0031308001, 0.0031308001, 0.0031308001) ? u_xlat16_3 : u_xlat16_5;


        float4 finalColor;
        finalColor.rgb = u_xlat16_3 * u_xlat16_2;
        finalColor.a = dot(saturate(lut), float3(0.2126729, 0.7151522, 0.072175004));



        return finalColor;







        // return half4(uv, 0, 1.0);
        //


        // ================================ URP ================================
        // half3 color = (0.0).xxx;

        // #if _CHROMATIC_ABERRATION
        //     {
        //         // Very fast version of chromatic aberration from HDRP using 3 samples and hardcoded
        //         // spectral lut. Performs significantly better on lower end GPUs.
        //         float2 coords = 2.0 * uv - 1.0;
        //         float2 end = uv - coords * dot(coords, coords) * ChromaAmount;
        //         float2 delta = (end - uv) / 3.0;

        //         half r = SAMPLE_TEXTURE2D_X(_SourceTex, sampler_LinearClamp, uvDistorted).x;
        //         half g = SAMPLE_TEXTURE2D_X(_SourceTex, sampler_LinearClamp, DistortUV(delta + uv)).y;
        //         half b = SAMPLE_TEXTURE2D_X(_SourceTex, sampler_LinearClamp, DistortUV(delta * 2.0 + uv)).z;

        //         color = half3(r, g, b);
        //     }
        // #else
        //     {
        //         color = SAMPLE_TEXTURE2D_X(_SourceTex, sampler_LinearClamp, uvDistorted).xyz;
        //     }
        // #endif


        // #if defined(BLOOM)
        //     {
        //         #if _BLOOM_HQ && !defined(SHADER_API_GLES)
        //             half4 bloom = SampleTexture2DBicubic(TEXTURE2D_X_ARGS(_Bloom_Texture, sampler_LinearClamp), uvDistorted, _Bloom_Texture_TexelSize.zwxy, (1.0).xx, unity_StereoEyeIndex);
        //         #else
        //             half4 bloom = SAMPLE_TEXTURE2D_X(_Bloom_Texture, sampler_LinearClamp, uvDistorted);
        //         #endif

        //         #if UNITY_COLORSPACE_GAMMA
        //             bloom.xyz *= bloom.xyz; // γ to linear
        //         #endif

        //         UNITY_BRANCH
        //         if (BloomRGBM > 0)
        //         {
        //             bloom.xyz = DecodeRGBM(bloom);
        //         }

        //         bloom.xyz *= BloomIntensity;
        //         color += bloom.xyz * BloomTint;

        //         #if defined(BLOOM_DIRT)
        //             {
        //                 // UVs for the dirt texture should be DistortUV(uv * DirtScale + DirtOffset) but
        //                 // considering we use a cover-style scale on the dirt texture the difference
        //                 // isn't massive so we chose to save a few ALUs here instead in case lens
        //                 // distortion is active.
        //                 half3 dirt = SAMPLE_TEXTURE2D(_LensDirt_Texture, sampler_LinearClamp, uvDistorted * LensDirtScale + LensDirtOffset).xyz;
        //                 dirt *= LensDirtIntensity;
        //                 color += dirt * bloom.xyz;
        //             }
        //         #endif
        //     }
        // #endif

        // // To save on variants we'll use an uniform branch for vignette. Lower end platforms
        // // don't like these but if we're running Uber it means we're running more expensive
        // // effects anyway. Lower-end devices would limit themselves to on-tile compatible effect
        // // and thus this shouldn't too much of a problem (famous last words).
        // UNITY_BRANCH
        // if (VignetteIntensity > 0)
        // {
        //     color = ApplyVignette(color, uvDistorted, VignetteCenter, VignetteIntensity, VignetteRoundness, VignetteSmoothness, VignetteColor);
        // }

        // // Color grading is always enabled when post-processing/uber is active

        // {
        // color = ApplyColorGrading(color, PostExposure, TEXTURE2D_ARGS(_InternalLut, sampler_LinearClamp), LutParams, TEXTURE2D_ARGS(_UserLut, sampler_LinearClamp), UserLutParams, UserLutContribution);
        // }

        // #if _FILM_GRAIN
        //     {
        //         color = ApplyGrain(color, uv, TEXTURE2D_ARGS(_Grain_Texture, sampler_LinearRepeat), GrainIntensity, GrainResponse, GrainScale, GrainOffset);
        //     }
        // #endif

        // // When Unity is configured to use gamma color encoding, we ignore the request to convert to gamma 2.0 and instead fall back to sRGB encoding
        // #if _GAMMA_20 && !UNITY_COLORSPACE_GAMMA
        //     {
        //         color = LinearToGamma20(color);
        //     }
        //     // Back to sRGB
        // #elif UNITY_COLORSPACE_GAMMA || _LINEAR_TO_SRGB_CONVERSION
        //     {
        //         color = GetLinearToSRGB(color);
        //     }
        // #endif

        // #if _DITHERING
        //     {
        //         color = ApplyDithering(color, uv, TEXTURE2D_ARGS(_BlueNoise_Texture, sampler_PointRepeat), DitheringScale, DitheringOffset);
        //         // Assume color > 0 and prevent 0 - ditherNoise.
        //         // Negative colors can cause problems if fed back to the postprocess via render to FP16 texture.
        //         color = max(color, 0);
        //     }
        // #endif



        // return half4(color, 1.0);

    }

    ENDHLSL

    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" }
        LOD 100
        ZTest Always ZWrite Off Cull Off

        Pass
        {
            Name "UberPost"

            HLSLPROGRAM
            #pragma vertex FullscreenVert
            #pragma fragment Frag
            ENDHLSL
        }
    }
}
