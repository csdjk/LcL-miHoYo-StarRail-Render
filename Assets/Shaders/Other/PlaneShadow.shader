Shader "lcl/PlaneShadow"
{
    Properties
    {
        _ShadowColor ("ShadowColor", Color) = (0, 0, 0, 1)
        _Falloff ("Falloff", Range(0, 1)) = 0.5
        _Height ("Height", float) = 1
        [Toggle(_CUSTOM_LIGHT_DIR)] _CUSTOM_LIGHT_DIR ("Custom Light", float) = 0
        [LightDir]_CustomLightDir ("Custom Light Dir", Vector) = (0, 0, 0, 1)
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "Queue" = "Transparent" }
        Pass
        {
            Tags { "LightMode" = "UniversalForward" }

            Stencil
            {
                Ref 1
                Comp NotEqual
                Pass Replace
            }
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite off

            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            #pragma multi_compile _ _CUSTOM_LIGHT_DIR


            float4 _ShadowColor;
            float _Falloff;
            float _Height;
            float3 _CustomLightDir;

            struct a2v
            {
                float4 vertex : POSITION;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float3 worldPos : TEXCOORD0;
            };

            v2f vert(a2v v)
            {
                float3 worldPos = mul(UNITY_MATRIX_M, v.vertex).xyz;
                #if defined(_CUSTOM_LIGHT_DIR)
                    float3 lightDir = _CustomLightDir;

                #else
                    Light mainLight = GetMainLight();
                    float3 lightDir = mainLight.direction;

                #endif

                float3 shadowPos;
                shadowPos.y = min(worldPos .y, _Height);
                shadowPos.xz = worldPos .xz - lightDir.xz * max(0, worldPos .y - _Height) / lightDir.y;

                v2f o;
                o.vertex = TransformWorldToHClip(shadowPos);
                o.worldPos = shadowPos;

                return o;
            }

            half4 frag(v2f i) : SV_Target
            {
                float4 Color = _ShadowColor;
                float3 center = float3(UNITY_MATRIX_M[0].w, UNITY_MATRIX_M[1].w, UNITY_MATRIX_M[2].w);
                //计算阴影衰减
                float falloff = 1 - saturate(distance(i.worldPos, center) * _Falloff);
                Color.a *= falloff;
                return Color;
            }
            ENDHLSL
        }
    }
}