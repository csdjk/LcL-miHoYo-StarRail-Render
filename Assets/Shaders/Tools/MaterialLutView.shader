Shader "LcL/MaterialLutView"
{
    Properties
    {
        _LightMap ("LightMap", 2D) = "white" { }
        _MaterialValuesPackLUT ("MaterialValuesPackLUT", 2D) = "white" { }
        _Layer ("Layer", int) = 0
        [KeywordEnum(Texture, Texture_R, Texture_G, Texture_B, Texture_A)] _ShowValue ("Pass Value", Int) = 0

        [Toggle(_RAMP_ON)] _RAMP_ON ("Ramp", float) = 0
        _DiffuseRampMultiTex ("Diffuse Ramp Texture", 2D) = "white" { }
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" }

        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        CBUFFER_START(UnityPerMaterial)
            int _Layer;
        CBUFFER_END
        ENDHLSL

        Pass
        {
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma multi_compile _SHOWVALUE_TEXTURE _SHOWVALUE_TEXTURE_R _SHOWVALUE_TEXTURE_G _SHOWVALUE_TEXTURE_B _SHOWVALUE_TEXTURE_A
            #pragma multi_compile _ _RAMP_ON

            #pragma vertex vert
            #pragma fragment frag

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
                float3 normalWS : TEXCOORD1;
            };

            TEXTURE2D(_LightMap);
            SAMPLER(sampler_LightMap);

            TEXTURE2D(_MaterialValuesPackLUT);
            SAMPLER(sampler_MaterialValuesPackLUT);

            TEXTURE2D(_DiffuseRampMultiTex);
            SAMPLER(sampler_DiffuseRampMultiTex);
            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs positionInputs = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionCS = positionInputs.positionCS;
                output.uv = input.uv;

                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normalOS, input.tangentOS);
                output.normalWS = normalInputs.normalWS;
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                half4 mask = SAMPLE_TEXTURE2D(_LightMap, sampler_LightMap, input.uv);

                float rampLevel = floor(mask.a * 8.0);
                rampLevel = frac(0.125 * rampLevel) * 8;

                float2 packuv = float2(rampLevel.x, _Layer);
                float4 col = LOAD_TEXTURE2D(_MaterialValuesPackLUT, packuv);

                float3 res = 1;
                #ifdef _SHOWVALUE_TEXTURE
                    res = col;
                #elif _SHOWVALUE_TEXTURE_R
                    res = col.r;
                #elif _SHOWVALUE_TEXTURE_G
                    res = col.g;
                #elif _SHOWVALUE_TEXTURE_B
                    res = col.b;
                #elif _SHOWVALUE_TEXTURE_A
                    res = col.a;
                #endif

                #if defined(_RAMP_ON)
                    Light mainLight = GetMainLight();

                    half NdotL = saturate(dot(input.normalWS, mainLight.direction));
                    half halfLambert = saturate(NdotL * 0.5 + 0.5);

                    float2 diffuseRampUV = float2(halfLambert, (rampLevel * 2 + 1) * 0.0625);

                    half3 ramp = SAMPLE_TEXTURE2D(_DiffuseRampMultiTex, sampler_DiffuseRampMultiTex, diffuseRampUV).rgb;

                    return half4(ramp, 1);
                #endif

                return half4(res, 1);
            }
            ENDHLSL
        }
    }
}