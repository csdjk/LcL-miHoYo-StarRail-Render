Shader "Hidden/LcL/ToonPost"
{
    HLSLINCLUDE
    #pragma exclude_renderers gles
    // #pragma multi_compile_local_fragment _ _DISTORTION
    // #pragma multi_compile_local_fragment _ _CHROMATIC_ABERRATION
    #pragma multi_compile_local_fragment _ _BLOOM_LQ _BLOOM_HQ _BLOOM_LQ_DIRT _BLOOM_HQ_DIRT
    // #pragma multi_compile_local_fragment _ _HDR_GRADING _TONEMAP_ACES _TONEMAP_NEUTRAL
    // #pragma multi_compile_local_fragment _ _FILM_GRAIN
    // #pragma multi_compile_local_fragment _ _DITHERING
    #pragma multi_compile_local_fragment _ _GAMMA_20 _LINEAR_TO_SRGB_CONVERSION
    // #pragma multi_compile_local_fragment _ _USE_FAST_SRGB_LINEAR_CONVERSION
    // #pragma multi_compile _ _USE_DRAW_PROCEDURAL

    #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
    #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Filtering.hlsl"
    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
    #include "Packages/com.unity.render-pipelines.universal/Shaders/PostProcessing/Common.hlsl"
    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Debug/DebuggingFullscreen.hlsl"


    // float _BloomIntensity 0.00
    // float4 _EnableEffect0  0.00, 0.00, 0.00, 0.00
    // float _LightenIntensity 0.00
    
    // _Lut2DTexParam = (1 / lut_width, 1 / lut_height, lut_height - 1)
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

    // _UserLut_Params = (1 / lut_width, 1 / lut_height, lut_height - 1)
    float4 _UserLut_Params;

    // ================================  ================================
    float4 _Lut_Params;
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
        float4 sourceTex = SAMPLE_TEXTURE2D(_SourceTex, sampler_LinearClamp, uv);

        float3 color = max(sourceTex.xyz, 0.0);


        // ================================ Bloom ================================
        #if defined(BLOOM)
            {
                half4 bloom = SAMPLE_TEXTURE2D(_Bloom_Texture, sampler_LinearClamp, uv);
                color = bloom.xyz * BloomIntensity + color;
            }
        #endif

        // ================================ LensFlare ================================
        // half4 lensFlare = SAMPLE_TEXTURE2D(_LensFlareTex, sampler_LinearClamp, uv);
        half4 lensFlare = float4(0, 0, 0, 0);
        color = color + lensFlare;


        if (0.0 < _LightenIntensity)
        {
            // half4 lighten = SAMPLE_TEXTURE2D(_LightenTex, sampler_LinearClamp, uv);
            half4 lighten = 0;
            lighten = lighten * _LightenIntensity;
            color = max(color, lighten.xyz);
        }
        // ================================ Vignette ================================
        if (_EnableEffect0.y != 0)
        {
            float3 vignette = ApplyVignetteToon(uv, VignetteCenter, VignetteIntensity, VignetteRoundness, VignetteSmoothness, VignetteColor);
            // GrainNoise
            float3 grainNoise = ComputeGrainNoise(gl_FragCoord.xy, vignette);
            color = grainNoise * color;
        }

        // ================================ Lut2D ================================
        float3 inputLutSpace = saturate(LinearToLogC(color));
        float3 outLut = ApplyLut2D(TEXTURE2D_ARGS(_UserLut, sampler_LinearClamp), inputLutSpace, UserLutParams);
        color = lerp(color, outLut, UserLutContribution);
        

        //    float3 inputLutSpace = saturate(LinearToLogC(color));
        //     color = ApplyLut2D(TEXTURE2D_ARGS(_InternalLut, sampler_LinearClamp), inputLutSpace, LutParams);
        

        float4 finalColor;
        //最后的FinalPost 做了LinearToSRGB, 这里就不需要做了
        // finalColor.rgb = LinearToSRGB(color);
        finalColor.rgb = color;
        finalColor.a = Luminance(color);
        return finalColor;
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
