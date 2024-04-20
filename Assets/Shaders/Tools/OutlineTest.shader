Shader "LcL/OutlineTest"
{
    Properties
    {
        _BaseMap ("Texture", 2D) = "white" { }
        _BaseColor ("Colour", Color) = (1, 1, 1, 1)
        
        [Foldout]_TOON_OUT_LINE ("Outline", float) = 1
        [Toggle()] _UseSelfOutline ("UseSelfOutline", float) = 1
        _OutlineColor0 ("Outline Color", Color) = (0, 0, 0, 0)
        _OutlineWidth ("Outline Width", Range(0, 0.2)) = 0.005
        _OutlineScale ("Outline Scale", Range(0, 1)) = 0.015
        _OutlineOffset ("Outline Offset", Range(0, 1)) = 0
        _OutlineExtdStart ("Outline Extd Start", Range(0, 10)) = 6.52
        _OutlineExtdMax ("Outline Extd Max", Range(0, 30)) = 18.16
        [ShowIf(_TOON_HAIR, 0)]_ES_OutLineLightedVal ("OutLineLightedVal", Range(0, 1)) = 0
        [ShowIf(_TOON_HAIR, 0)]_ES_OutLineDarkenVal ("OutLineDarkenVal", Range(0, 1)) = 0.0
        [FoldoutEnd]_OffsetFactor ("Offset Factor", Range(-10, 10)) = -0.3

        _ShowPartID ("ShowPartID", Int) = 0
        _HideCharaParts ("HideCharaParts", Int) = 0
        _HideNPCParts ("HideNPCParts", Int) = 0
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" }

        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        

        CBUFFER_START(UnityPerMaterial)
            //OutLine---------------------
            float _UseSelfOutline;
            float4 _OutlineColor0;
            float _OutlineWidth;
            float _OutlineOffset;
            float _OutlineScale;
            float _OutlineExtdStart;
            float _OutlineExtdMax;
            float _OutlineColorIntensity;
            float _ES_OutLineDarkenVal;
            float _ES_OutLineLightedVal;

            int _ShowPartID;
            int _HideCharaParts;
            int _HideNPCParts;
        CBUFFER_END
        ENDHLSL

        Pass
        {
            Tags { "LightMode" = "ToonOutlineLit" }
            Offset [_OffsetFactor], 0

            Cull Front
            //    ZWrite Off

            HLSLPROGRAM
            #pragma shader_feature _TOON_HAIR
            #pragma shader_feature _TOON_HORN
            #pragma shader_feature _USE_MATERIAL_VALUES_LUT

            #pragma vertex ToonOutlineVertex
            #pragma fragment ToonOutlineFragment

            #include "Assets/Shaders/Actor/ToonOutlineCore.hlsl"

            ENDHLSL
        }
    }
}
