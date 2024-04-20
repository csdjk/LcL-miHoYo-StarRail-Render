Shader "LcL/ToonBody"
{
    Properties
    {
        [Enum(UnityEngine.Rendering.CullMode)]_CullMode ("CullMode", float) = 2
        [RenderType]_RenderType ( "RenderType", float) = 0
        [Toggle(_TOON_BACK_COLOR)]_TOON_BACK_COLOR ("Back Color", float) = 0
        [Toggle(_TOON_HAIR)]_TOON_HAIR ("Is Hair", float) = 0
        [Toggle(_TOON_HORN)]_TOON_HORN ("Is Horn", float) = 0

        _BaseMap ("Base Texture", 2D) = "white" { }
        _BaseColor ("Base Color", Color) = (1, 1, 1, 1)
        [ShowIf(_TOON_HAIR)]_BackColor ("Base Color", Color) = (1, 1, 1, 1)

        [NoScaleOffset]_LightMap ("LightMap(R-Outline,G-AO,B-Specular,A-RampLevel)", 2D) = "white" { }

        [Foldout()]_EMISSION ("Emission", float) = 0
        _EmissionThreshold ("Emission Threshold", Range(0, 1)) = 0.5
        [ShowIf(_USE_MATERIAL_VALUES_LUT, 0)]_mBloomIntensity0 ("Bloom Intensity 0", Range(0, 10)) = 1
        [FoldoutEnd]_EmissionIntensity ("Emission Intensity", Range(0, 10)) = 3


        [Foldout]_DIFFUSE_RAMP ("Ramp", float) = 0
        _DiffuseRampMultiTex ("Diffuse Ramp Texture", 2D) = "white" { }
        _DiffuseCoolRampMultiTex ("Diffuse Cool Ramp Texture", 2D) = "white" { }
        [FoldoutEnd]_RampLevel ("Ramp Level", int) = 8


        [Foldout(_USE_MATERIAL_VALUES_LUT)]_USE_MATERIAL_VALUES_LUT ("UseMaterialValuesLUT", float) = 1
        [ShowIf(_USE_MATERIAL_VALUES_LUT)]_MaterialValuesPackLUT ("MaterialValuesPackLUT", 2D) = "white" { }
        [FoldoutEnd]_ES_AddColor ("ES Add Color", Color) = (0, 0, 0, 1)

        [Foldout]_Specular ("Specular", float) = 0
        [ShowIf(_USE_MATERIAL_VALUES_LUT, 0)]_SpecularColor0 ("Specular Color", Color) = (1, 1, 1, 1)
        [ShowIf(_USE_MATERIAL_VALUES_LUT, 0)]_SpecularIntensity0 ("Specular Intensity", Range(0, 1)) = 1
        [ShowIf(_USE_MATERIAL_VALUES_LUT, 0)]_SpecularRoughness0 ("Specular Roughness", Range(0, 1)) = 0.1
        [ShowIf(_USE_MATERIAL_VALUES_LUT, 0)]_SpecularShininess0 ("Specular Shininess", Range(0, 100)) = 10
        [ShowIf(_TOON_HAIR)]_SpecularShadowOffset ("Specular Shadow Offset", Range(0, 1)) = 0.75
        [ShowIf(_TOON_HAIR)]_SpecularShadowIntensity ("Specular Shadow Intensity", Range(0, 1)) = 0

        _ES_SPColor ("ES SP Color", Color) = (1, 1, 1, 1)
        [FoldoutEnd]_ES_SPIntensity ("SP Intensity", Range(0, 10)) = 1

        [Foldout]_Fresnel ("Fresnel", float) = 0
        _FresnelColor ("Fresnel Color", Color) = (1, 1, 1, 1)
        _FresnelColorStrength ("Fresnel Color Strength", Range(0, 1)) = 1
        [FoldoutEnd]_FresnelBSI ("Fresnel BSI", Vector) = (1, 1, 0, 0)

        [Foldout]_RimShadow ("Rim Shadow", float) = 0
        _RimShadowColor ("Rim Shadow Color", Color) = (1, 1, 1, 1)
        _RimShadowCt ("Rim Shadow Ct", Range(0, 10)) = 1
        _RimShadowWidth ("Rim Shadow Width", Range(0, 10)) = 1
        _RimShadowFeather ("Rim Shadow Feather", Range(0, 1)) = 0.01
        _RimShadowIntensity ("Rim Shadow Intensity", Range(0, 3)) = 0
        [FoldoutEnd]_RimShadowOffset ("Rim Shadow Offset ", Vector) = (0, 0, 0)

        [Foldout]_ES_RimShadow ("ES Rim Shadow", float) = 0
        _ES_RimShadowColor ("ES Rim Shadow Color", Color) = (1.00, 1.00, 1.00, 0.50196)
        [FoldoutEnd]_ES_RimShadowIntensity ("ES Rim Shadow Intensity", Range(0, 3)) = 1

        [Foldout(_DEPTH_RIM_LIGHT)]_DEPTH_RIM_LIGHT ("Depth Rim Light", float) = 0
        _RimLightMode ("Rim Light Mode", Range(0, 1)) = 1
        [Gama]_RimColor0 ("Rim Light Color", Color) = (1, 1, 1, 1)
        _RimWidth ("Rim Width", Range(0, 10)) = 2
        _Rimintensity ("Rim Intensity", Range(0, 10)) = 1
        _RimDark0 ("Rim Dark0", Range(0, 1)) = 0.5
        _RimEdge ("Rim Edge", Range(0, 1)) = 0.015
        _RimEdgeSoftness0 ("Rim Edge Softness0", Range(0, 1)) = 0.90
        _ES_RimLightColor ("ES Rim Light Color", Color) = (1, 1, 1, 1)
        _ES_RimLightOffset ("ES Rim Light Offset", Vector) = (0, 0, 0, 0)
        _ES_RimLightWidth ("ES Rim Light Width", Range(0, 5)) = 1
        [FoldoutEnd]_ES_RimLightIntensity ("ES Rim Light Intensity", Range(0, 5)) = 1

        [Foldout]_HeightLerp ("Height Lerp", float) = 0
        _ES_HeightLerpTop ("ES Height Lerp Top", Range(0, 1)) = 0.2
        _ES_HeightLerpBottom ("ES Height Lerp Bottom", Range(0, 1)) = 0.4
        //注意Color.a 在线性空间, 0.5 = pow(0.218,0.45)
        _ES_HeightLerpTopColor ("ES Height Lerp Top Color", Color) = (1, 1, 1, 0.5)
        _ES_HeightLerpMiddleColor ("ES Height Lerp Middle Color", Color) = (1, 1, 1, 0.5)
        _ES_HeightLerpBottomColor ("ES Height Lerp Bottom Color", Color) = (0.3125, 0.3125, 0.484, 0.5)
        [FoldoutEnd]_CharaWorldSpaceOffset ("Chara World Space Offset", Vector) = (0, 0, 0, 0)

        [Foldout]_CharacterOnly ("Character Only", float) = 0
        _ShadowRamp ("Shadow Ramp", Range(0, 1)) = 1

        _ES_LevelHighLight ("ES Level HighLight", Range(0, 1)) = 1
        _ES_LevelMid ("ES Level Mid", Range(0, 1)) = 0.55
        _ES_LevelShadow ("ES Level Shadow", Range(0, 1)) = 0
        _ES_LevelHighLightColor ("ES Level HighLight Color", Color) = (1, 1, 1, 0.5)
        _ES_LevelShadowColor ("ES Level Shadow Color", Color) = (1, 1, 1, 0.5)
        [ShowIf(_TOON_HAIR, 0)]_ES_LevelSkinLightColor ("ES Level Skin Light Color", Color) = (1, 1, 1, 0.5)
        [ShowIf(_TOON_HAIR, 0)]_ES_LevelSkinShadowColor ("ES Level Skin Shadow Color", Color) = (1, 1, 1, 0.5)

        //hair 1,
        [Toggle(_ES_LEVEL_ADJUST_ON)]_ES_LEVEL_ADJUST_ON ("Level Adjust ON", float) = 1
        _NewLocalLightStrength ("New Local Light Strength", Vector) = (0, 0, 0, 0)
        _CharacterLocalMainLightDark ("CharacterLocalMainLightDark", Vector) = (0, 0, 0)
        _CharacterLocalMainLightDark1 ("CharacterLocalMainLightDark1", Vector) = (0, 0, 0)
        _CharacterLocalMainLightColor1 ("CharacterLocalMainLightColor1", Color) = (1, 1, 1, 1)
        _CharacterLocalMainLightColor2 ("CharacterLocalMainLightColor2", Color) = (1, 1, 1, 1)
        [FoldoutEnd]_ES_CharacterShadowFactor ("ES_CharacterShadowFactor", Range(0, 1)) = 1

        _CustomMainLightDir ("Custom Main Light Dir", Vector) = (0, 0, 0, 0)

        [Foldout]_TOON_OUT_LINE ("Outline", float) = 1
        [Toggle()] _UseSelfOutline ("UseSelfOutline", float) = 1
        _OutlineColor0 ("Outline Color", Color) = (0, 0, 0, 0)
        _OutlineWidth ("Outline Width", Range(0, 0.2)) = 0.015
        _OutlineColorIntensity ("Outline Color Intensity", Range(0, 1)) = 0.0
        [ShowIf(_TOON_HAIR, 0)]_ES_OutLineLightedVal ("OutLineLightedVal", Range(0, 1)) = 0
        [ShowIf(_TOON_HAIR, 0)]_ES_OutLineDarkenVal ("OutLineDarkenVal", Range(0, 1)) = 0.0
        
        _OutlineScale ("Outline Scale", Range(0, 1)) = 0.015
        _OutlineOffset ("Outline Offset", Range(0, 1)) = 0
        _OutlineExtdStart ("Outline Extd Start", Range(0, 10)) = 6.52
        _OutlineExtdMax ("Outline Extd Max", Range(0, 30)) = 18.16
        [FoldoutEnd]_OffsetFactor ("Offset Factor", Range(-10, 10)) = 0
        //    _OffsetUnits ("Offset Units", Range(-10, 10)) = -0.3


        _ShowPartID ("ShowPartID", Int) = 0
        _HideCharaParts ("HideCharaParts", Int) = 0
        _HideNPCParts ("HideNPCParts", Int) = 0
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" }
        Cull [_CullMode]

        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

        CBUFFER_START(UnityPerMaterial)
            float4 _BaseMap_ST;
            float4 _BaseColor;
            float4 _BackColor;
            float _EmissionIntensity;
            float _EmissionThreshold;

            int _ShowPartID;
            int _HideCharaParts;
            int _HideNPCParts;
            
            float _Cutoff;
            float _ShadowThreshold;
            float _ShadowSmoothness;

            float4 _CharacterLocalMainLightColor1;
            float4 _CharacterLocalMainLightColor2;
            float4 _CharacterLocalMainLightDark;
            float4 _CharacterLocalMainLightDark1;
            float _ShadowRamp;

            int _RampLevel;
            float _ES_Indoor;
            float _ES_LEVEL_ADJUST_ON;
            float _ES_CharacterToonRampMode;
            float _ES_CharacterDisableLocalMainLight;
            float4 _ES_RimShadowColor;
            float _ES_RimShadowIntensity;
            float _ES_CharacterShadowFactor;
            float4 _ES_LevelSkinLightColor;
            float4 _ES_LevelSkinShadowColor;
            float4 _ES_LevelHighLightColor;
            float4 _ES_LevelShadowColor;
            float _ES_LevelShadow;
            float _ES_LevelMid;
            float _ES_LevelHighLight;
            float _ES_IndoorCharShadowAsCookie;

            //pass2
            float4 _CustomMainLightDir;
            float4 _SpecularColor0;
            float _SpecularShininess0;
            float _SpecularIntensity0;
            float _SpecularRoughness0;
            float _SpecularShadowOffset;
            float _SpecularShadowIntensity;
            //

            float4 _FresnelColor;
            float4 _FresnelBSI;
            float _FresnelColorStrength;

            float4 _RimShadowColor;
            float _RimShadowCt;
            float _RimShadowWidth;
            float4 _RimShadowOffset;
            float _RimShadowFeather;
            float _RimShadowIntensity;
            float4 _CharaWorldSpaceOffset;

            float4 _ES_AddColor;
            float4 _ES_SPColor;
            float _ES_SPIntensity;
            float4 _ES_ShadowColor;
            float4 _NewLocalLightStrength;

            float _ES_HeightLerpTop;
            float _ES_HeightLerpBottom;
            float4 _ES_HeightLerpTopColor;
            float4 _ES_HeightLerpMiddleColor;
            float4 _ES_HeightLerpBottomColor;

            float _mBloomIntensity0;

            float _DEPTH_RIM_LIGHT;
            float4 _RimColor0;
            float _RimLightMode;
            float _RimWidth;
            float _RimEdge;
            float _RimEdgeSoftness0;
            float _Rimintensity;
            float _RimDark0;
            float4 _ES_RimLightColor;
            float2 _ES_RimLightOffset;
            float _ES_RimLightIntensity;
            float _ES_RimLightWidth;

            
            // float _RimLightThreshold;
            // float _RimLightSmoothness;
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
        CBUFFER_END


        TEXTURE2D(_LightMap);
        SAMPLER(sampler_LightMap);

        TEXTURE2D(_DiffuseRampMultiTex);
        SAMPLER(sampler_DiffuseRampMultiTex);

        TEXTURE2D(_DiffuseCoolRampMultiTex);
        SAMPLER(sampler_DiffuseCoolRampMultiTex);

        TEXTURE2D(_MaterialValuesPackLUT);
        SAMPLER(sampler_MaterialValuesPackLUT);
        ENDHLSL

        Pass
        {
            Tags { "LightMode" = "UniversalForward" }
            Blend SrcAlpha OneMinusSrcAlpha

            Stencil
            {
                Ref 1
                Comp always
                Pass replace
            }
            
            HLSLPROGRAM
            #pragma prefer_hlslcc gles
            #pragma only_renderers gles gles3 glcore d3d11

            #pragma vertex vert
            #pragma fragment frag

            #pragma shader_feature _TOON_HAIR
            #pragma shader_feature _TOON_HORN
            #pragma shader_feature _TOON_BACK_COLOR
            #pragma shader_feature _USE_MATERIAL_VALUES_LUT

            // URP Keywords
            // #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
            // #pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _ADDITIONAL_LIGHT_SHADOWS
            #pragma multi_compile _ _SHADOWS_SOFT
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN

            #pragma multi_compile_fog

            // Includes
            // #include "ToonLighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/SurfaceInput.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;
                float4 color : COLOR;
                float2 uv : TEXCOORD0;
                float2 uv2 : TEXCOORD1;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float4 color : COLOR;
                float4 uv : TEXCOORD0;
                float3 positionWS : TEXCOORD2;
                float3 normalWS : TEXCOORD3;
                float4 tangentWS : TEXCOORD4;
                float3 viewDirWS : TEXCOORD5;
                half4 fogFactorAndVertexLight : TEXCOORD6;

                #ifdef REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR
                    float4 shadowCoord : TEXCOORD7;
                #endif
            };
            
            Varyings vert(Attributes input)
            {
                Varyings output;

                // _ShowPartID = 253
                // _HideCharaParts = 1
                //隐藏部位 (隐藏), (显示),
                //color.yz = (0.00784 1.00),   (0.01569,1.00)
                //u_xlati1  = (2,256) , (4,256)
                int2 hideMask = int2(input.color.yx * float2(256.0, 256.0));
                //hideMask  = (0,0) , (4,0)
                // hideMask.x = 1;

                //    00000010 (2)
                //  & 11111101 (253)
                // -----------
                //    00000000 (hideMask)
                hideMask = int2(hideMask & _ShowPartID);
                //hidePart = (true,false)
                bool2 hidePart = int4(0, 0, 0, 0) < int4(_HideCharaParts, _HideNPCParts, _HideCharaParts, _HideNPCParts).xy;

                hideMask.x = hidePart.x ? hideMask.x : (hidePart.y ? hideMask.y : 1);
                //--------------

                VertexPositionInputs positionInputs = GetVertexPositionInputs(input.positionOS.xyz);
                // output.positionCS = positionInputs.positionCS;
                output.positionCS = hideMask.x > 0 ? positionInputs.positionCS : float4(-99, -99, -99, 1);
                output.uv.xy = TRANSFORM_TEX(input.uv, _BaseMap);
                output.uv.zw = input.uv2;
                output.color = input.color;
                output.positionWS = positionInputs.positionWS;
                output.viewDirWS = GetWorldSpaceViewDir(positionInputs.positionWS);

                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normalOS, input.tangentOS);
                output.normalWS = normalInputs.normalWS;
                real sign = input.tangentOS.w * GetOddNegativeScale();
                output.tangentWS = half4(normalInputs.tangentWS.xyz, sign);

                half3 vertexLight = VertexLighting(positionInputs.positionWS, normalInputs.normalWS);
                half fogFactor = ComputeFogFactor(positionInputs.positionCS.z);

                output.fogFactorAndVertexLight = half4(fogFactor, vertexLight);

                #ifdef REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR
                    output.shadowCoord = GetShadowCoord(positionInputs);
                #endif

                return output;
            }

            InputData InitializeInputData(Varyings input)
            {
                InputData inputData = (InputData)0;
                inputData.positionWS = input.positionWS;
                inputData.normalWS = NormalizeNormalPerPixel(input.normalWS);
                inputData.viewDirectionWS = SafeNormalize(input.viewDirWS);

                #if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
                    inputData.shadowCoord = input.shadowCoord;
                #elif defined(MAIN_LIGHT_CALCULATE_SHADOWS)
                    inputData.shadowCoord = TransformWorldToShadowCoord(inputData.positionWS);
                #else
                    inputData.shadowCoord = float4(0, 0, 0, 0);
                #endif

                inputData.fogCoord = input.fogFactorAndVertexLight.x;
                inputData.vertexLighting = input.fogFactorAndVertexLight.yzw;
                return inputData;
            }

            float miHaYoCalculateDepthRimLight(float2 screenPos, float rimLightWidth, float rimEdgeSoftness, float depth)
            {
                // float depthSelf = SAMPLE_TEXTURE2D_LOD(_CameraDepthTexture, sampler_CameraDepthTexture, screenPos, 0).r;
                // depthSelf = Linear01Depth(depthSelf, _ZBufferParams);
                float depthSelf = Linear01Depth(depth, _ZBufferParams);

                float width = rimLightWidth / (depthSelf * _ProjectionParams.z + 3.0);

                float2 offset;
                offset.x = width + _ES_RimLightOffset.x * 0.01 + screenPos.x;
                offset.y = _ES_RimLightOffset.y * 0.01 + screenPos.y;

                float depthOffset = SAMPLE_TEXTURE2D_LOD(_CameraDepthTexture, sampler_CameraDepthTexture, offset, 0).r;
                depthOffset = Linear01Depth(depthOffset, _ZBufferParams);

                // Depth Diff
                float depthDiff = depthOffset -depthSelf;

                depthDiff = pow(max(depthDiff, 0.000001), _RimEdge);
                depthDiff = smoothstep(0.0, 1.0, (depthDiff - 0.82) * 12.5);
                
                depthDiff = rimEdgeSoftness < depthDiff ? depthDiff : 0;
                return depthDiff;
            }

            half4 frag(Varyings input, half facing : VFACE) : SV_Target
            {
                InputData inputData = InitializeInputData(input);

                half2 screenUV = input.positionCS.xy / _ScaledScreenParams.xy;
                //所有角色贴图不要开启Mipmap
                half4 baseMap = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, input.uv.xy);
                half4 baseColor = _BaseColor;

                #ifdef _TOON_BACK_COLOR
                    half4 backMap = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, input.uv.zw);
                    baseMap = facing > 0 ? baseMap : backMap;
                    baseColor = facing > 0 ? _BaseColor : _BackColor;
                #endif

                half4 albedo = baseMap * baseColor;

                //r = Outline, g = AO, b = 高光强度
                //A 通道不同的颜色阈值（8个色阶）用于区分部位，进行Ramp的区分采样
                half4 mask = SAMPLE_TEXTURE2D(_LightMap, sampler_LightMap, facing > 0 ? input.uv.xy : input.uv.zw);

                #ifdef _TOON_HAIR
                    half shadowAO = (mask.y + mask.y);
                #else
                    half shadowAO = (mask.y + mask.y) * input.color.x;
                #endif

                // A通道不同的颜色阈值（8个色阶）用于区分部位，进行Ramp的区分采样
                float rampLevel = floor(mask.a * 8.0);
                rampLevel = frac(0.125 * rampLevel) * 8;

                Light mainLight = GetMainLight(inputData.shadowCoord);


                half3 lightColor = mainLight.color;
                // half3 lightDir = mainLight.direction;
                // half shadowAtten = mainLight.shadowAttenuation;
                half shadowAtten = 1;

                float3 viewDirWS = inputData.viewDirectionWS;
                float3 lightDir = _CustomMainLightDir.xyz - _MainLightPosition.xyz;
                lightDir = _CustomMainLightDir.www * lightDir.xyz + _MainLightPosition.xyz;
                float3 halfDir = normalize(lightDir + viewDirWS);
                float3 normalWS = inputData.normalWS;

                float face = facing > 0 ? 1 : - 1;
                normalWS = face * normalWS;

                float3 normalVS = TransformWorldToViewDir(normalWS);
                float3 viewDirVS = TransformWorldToViewDir(viewDirWS);

                float NdotV = dot(normalWS, viewDirWS);
                float NdotH = dot(normalWS, halfDir);

                half NdotL = saturate(dot(inputData.normalWS, mainLight.direction));
                half halfLambert = saturate(NdotL * 0.5 + 0.5);

                #ifdef _TOON_HAIR
                    halfLambert = dot(halfLambert.xx, shadowAO.xx);
                #else
                    halfLambert = dot(halfLambert.xx, shadowAO.xx) * shadowAO;
                #endif

                halfLambert = clamp(halfLambert, 0.0, 1.0);
                //...

                float characterShadowFactor = min(1, _ES_CharacterShadowFactor * halfLambert);

                
                //Diffuse Ramp UV
                half halfLambert2 = halfLambert * 0.85 + 0.15;
                half2 diffuseRampUV;
                diffuseRampUV.x = _ShadowRamp < characterShadowFactor ? 1 : halfLambert2;
                #ifdef _TOON_HAIR
                    diffuseRampUV.y = 0.0625;
                #else
                    //y 可以直接取 mask.a , 但是为了容错, 用rampLevel
                    diffuseRampUV.y = (rampLevel * 2 + 1) * 0.0625;
                    // diffuseRampUV.y = mask.a ;
                #endif


                half3 ramp = SAMPLE_TEXTURE2D(_DiffuseRampMultiTex, sampler_DiffuseRampMultiTex, diffuseRampUV).rgb;
                half3 rampCool = SAMPLE_TEXTURE2D(_DiffuseCoolRampMultiTex, sampler_DiffuseCoolRampMultiTex,
                diffuseRampUV).rgb;

                float _ES_CharacterToonRampMode = 0;
                float _CharacterToonRampModeCompensation = 0;

                float rampMode = _ES_CharacterToonRampMode - _CharacterToonRampModeCompensation;
                rampMode = clamp(rampMode, 0.0, 1.0);

                float3 rampColor = lerp(ramp.xyz, rampCool.xyz, rampMode);

                //---------------------------------------------
                float diffuseShadowMask = diffuseRampUV.x * 1 - 0.8;
                diffuseShadowMask = diffuseShadowMask * 10;
                diffuseShadowMask = 1 - smoothstep(0.0, 1.0, diffuseShadowMask.x);
                diffuseShadowMask = diffuseShadowMask * _NewLocalLightStrength.z;
                float3 characterLocalMainLightDark1 = diffuseShadowMask * (_CharacterLocalMainLightDark1.xyz - 1) + 1;
                float3 darkColor1 = characterLocalMainLightDark1 * rampColor;

                float3 characterLocalMainLightDark = diffuseShadowMask * (_CharacterLocalMainLightDark.xyz - 1) + 1;
                float3 darkColor = characterLocalMainLightDark * rampColor;

                float skinMask = round(rampLevel);
                darkColor = skinMask == 0.0 ? darkColor1 : darkColor;

                //----------------Ramp Diffuse----------------
                float isSkin = skinMask == 0.0 ? 0 : 1;

                float3 levelSkinLightColor = _ES_LevelSkinLightColor.www * _ES_LevelSkinLightColor.xyz;
                levelSkinLightColor = levelSkinLightColor + levelSkinLightColor;
                float3 levelSkinShadowColor = _ES_LevelSkinShadowColor.www * _ES_LevelSkinShadowColor.xyz;
                levelSkinShadowColor = levelSkinShadowColor + levelSkinShadowColor;

                float2 lightLevel = float2(_ES_LevelHighLight, _ES_LevelMid) - float2(_ES_LevelMid, _ES_LevelShadow);

                float3 rampDiffuse = darkColor - _ES_LevelMid.xxx;
                rampDiffuse = rampDiffuse / lightLevel.xxx;
                rampDiffuse = rampDiffuse * 0.5 + 0.5;
                rampDiffuse = clamp(rampDiffuse, 0.0, 1.0);

                float3 levelHightLightColor = _ES_LevelHighLightColor.www * _ES_LevelHighLightColor.xyz;
                #ifdef _TOON_HAIR
                    levelHightLightColor = levelHightLightColor * 2 * rampDiffuse;
                #else
                    levelHightLightColor = lerp(levelSkinLightColor, levelHightLightColor * 2, isSkin) * rampDiffuse;
                #endif


                float3 rampDiffuse2 = _ES_LevelMid.xxx - darkColor;
                rampDiffuse2 = rampDiffuse2 / lightLevel.yyy;
                rampDiffuse2 = -rampDiffuse2 * 0.5 + 0.5;
                rampDiffuse2 = clamp(rampDiffuse2, 0.0, 1.0);
                float3 levelShadowColor = _ES_LevelShadowColor.www * _ES_LevelShadowColor.xyz;

                #ifdef _TOON_HAIR
                    levelShadowColor = levelShadowColor * 2 * rampDiffuse2;
                #else
                    levelShadowColor = lerp(levelSkinShadowColor, levelShadowColor * 2, isSkin) * rampDiffuse2;
                #endif

                float diffuseMask = dot(darkColor, float3(1, 1, 1));
                //
                levelShadowColor = 2.9 < diffuseMask ? levelHightLightColor : levelShadowColor;
                // levelShadowColor = 0.5 < _ES_LEVEL_ADJUST_ON ? levelShadowColor : darkColor;
                // return half4(levelShadowColor,1);


                levelShadowColor = levelShadowColor * shadowAtten;
                levelShadowColor = levelShadowColor * albedo;


                // Rim Shadow light----------------------------
                #ifdef _USE_MATERIAL_VALUES_LUT
                    float3 packuv = float3(rampLevel.x, 5, 6);
                    float3 materialLUT = LOAD_TEXTURE2D(_MaterialValuesPackLUT, packuv.xy);
                    float3 materialLUT2 = LOAD_TEXTURE2D(_MaterialValuesPackLUT, packuv.xz);
                    float3 rimShadowColor = materialLUT;
                    float rimShadowWidth = materialLUT2.x;
                    float rimShadowFeather = materialLUT2.y;
                #else
                    float3 rimShadowColor = _RimShadowColor.rgb;
                    float rimShadowWidth = _RimShadowWidth;
                    float rimShadowFeather = _RimShadowFeather;
                #endif

                rimShadowColor = rimShadowColor * _ES_RimShadowColor.www * _ES_RimShadowColor.xyz;

                float3 viewDirVS_Offset = viewDirVS - _RimShadowOffset.xyz;
                viewDirVS_Offset = normalize(viewDirVS_Offset);
                float rim = dot(viewDirVS_Offset, normalVS);
                rim = saturate(rim);

                float rimShadow = max(1 - rim, 0.001);
                rimShadow = pow(rimShadow, _RimShadowCt) * rimShadowWidth;
                rimShadow = saturate(rimShadow);
                rimShadow = smoothstep(rimShadowFeather, 1, rimShadow);
                rimShadow = rimShadow * _RimShadowIntensity * _ES_RimShadowIntensity * 0.25;
                rimShadowColor = lerp(1, rimShadowColor * 2, rimShadow);


                //-----------------------------------------------------------------
                half3 prevPassColor = levelShadowColor * rimShadowColor;

                // return half4(prevPassColor, 1);

                //-----------------------------------------Pass 2-------------------------

                //Specular---------------------------------
                #ifdef _USE_MATERIAL_VALUES_LUT
                    //MaterialValuesPackLUT
                    packuv = float3(rampLevel.x, 1, 0);
                    materialLUT = LOAD_TEXTURE2D(_MaterialValuesPackLUT, packuv.xz);
                    materialLUT2 = LOAD_TEXTURE2D(_MaterialValuesPackLUT, packuv.xy);

                    float3 specularColor = materialLUT;
                    float specularRoughness = materialLUT2.y;
                    float specularIntensity = materialLUT2.z;
                    float specularShininess = materialLUT2.x;
                #else
                    float3 specularColor = _SpecularColor0.rgb;
                    float specularRoughness = _SpecularRoughness0;
                    float specularIntensity = _SpecularIntensity0;
                    float specularShininess = _SpecularShininess0;

                #endif

                float specular = pow(max(NdotH, 0.001), specularShininess);
                float3 SPColor = lerp(1, _ES_SPColor.xyz, _ES_SPColor.www);
                SPColor = SPColor * _ES_SPIntensity;
                specularColor = specularColor * SPColor;
                //-----------------------------------------
                // return half4(specular.xxx, 1);

                float invMaskZ = 1 - mask.z;
                half shadowValue = halfLambert * shadowAtten;

                #ifdef _TOON_HAIR
                    float specularShadow = _SpecularShadowOffset < shadowValue ? 1.0 : _SpecularShadowIntensity;
                    specular = min(specular, 1.0);
                    specular = smoothstep(invMaskZ - specularRoughness, invMaskZ + specularRoughness, specular);
                #else
                    specularRoughness = max(specularRoughness, 0.001);
                    specular = smoothstep(invMaskZ - specularRoughness, invMaskZ + specularRoughness,
                    specular * shadowAtten);
                #endif

                float3 specColor = specularColor * specular * specularIntensity;

                // -----------------------------------------


                //Emission---------------------------------
                half emissionThreshold = albedo.w - _EmissionThreshold;
                half emissionThresholdInv = max(1 - _EmissionThreshold, 0.001);
                half3 emissionFactor = saturate(emissionThreshold / emissionThresholdInv);
                emissionFactor = _EmissionThreshold < albedo.w ? emissionFactor : 0;

                half3 emissionColor = lerp(prevPassColor, albedo.xyz * _EmissionIntensity, emissionFactor);
                //-----------------------------------------
                // return half4(emissionColor, 1);

                //Fresnel---------------------------------
                float fresnel = 1 - abs(NdotV) - _FresnelBSI.x;
                fresnel = fresnel / _FresnelBSI.y;
                fresnel = saturate(fresnel);
                half3 fresnelColor = _FresnelColor.xyz * fresnel * _FresnelColorStrength;
                fresnelColor = max(fresnelColor, 0);
                //-----------------------------------------

                //Blend Color-----------------------------------------
                #ifdef _TOON_HAIR
                    albedo.rgb = albedo.rgb * specularShadow;
                #endif

                #ifdef _TOON_HORN
                    //horn
                    float3 color = (emissionColor * rimShadowColor + specColor) * lightColor + fresnelColor;
                    color = _ES_AddColor.xyz * albedo.xyz + color;

                #else
                    //body
                    float3 color = (specColor * albedo.xyz + emissionColor) * lightColor + fresnelColor.xyz;
                    color = _ES_AddColor.xyz * albedo.xyz + color;
                #endif
                // ---------------------------------------------------------


                //Depth Rim Light---------------------------------
                if (_DEPTH_RIM_LIGHT > 0.5)
                {
                    #ifdef _USE_MATERIAL_VALUES_LUT
                        packuv = float3(rampLevel.x, 3, 4);
                        materialLUT = LOAD_TEXTURE2D(_MaterialValuesPackLUT, packuv.xy).xyz;
                        materialLUT2 = LOAD_TEXTURE2D(_MaterialValuesPackLUT, packuv.xz).xyz;

                        float3 rimColor = materialLUT;
                        float rimEdgeSoftness = materialLUT2.y;
                        float rimDark = materialLUT2.z;
                    #else
                        float3 rimColor = _RimColor0;
                        float rimEdgeSoftness = _RimEdgeSoftness0;
                        float rimDark = _RimDark0;
                    #endif
                    
                    float rimLightWidth = _RimWidth * lerp(1, mask.x, _RimLightMode);
                    // float z = viewDirWS.z * normalWS.x - viewDirWS.x * normalWS.z;
                    float y = cross(viewDirWS, normalWS).y;
                    float signNV = y > 0 ? - 1.0 : 1.0;
                    // return y > 0 ? float4(0, 0, 0, 1) : 1.0;

                    rimLightWidth = rimLightWidth * 0.0055 * _ES_RimLightWidth * signNV;

                    float rimLight = miHaYoCalculateDepthRimLight(screenUV, rimLightWidth, rimEdgeSoftness, input.positionCS.z);
                    // return half4(rimLight.xxx,1);
                    rimColor = rimColor * (_ES_RimLightColor.www * _ES_RimLightColor.xyz);
                    rimColor = rimColor * _ES_RimLightIntensity * 0.5;
                    rimColor = rimColor * rimLight * _Rimintensity;

                    half rimColorLum = Luminance(rimColor);
                    half invNdotV = 1 - NdotV;
                    half lambertMask = (shadowValue * rimDark - rimDark) + 1;

                    float rimMask = rimColorLum * invNdotV * lambertMask;
                    rimMask = saturate(rimMask);
                    color = lerp(color, rimColor, rimMask);
                }
                // ---------------------------------------------------------


                //渐变---------------------------------------------------------
                //从上到下渐变mask(0-1), 角色世界坐标在y=0的位置
                float heightLerpBottom = max(_ES_HeightLerpBottom, 0.001) + _CharaWorldSpaceOffset.y;
                float heightLerp01 = 1 - smoothstep(_CharaWorldSpaceOffset.y, heightLerpBottom, input.positionWS.y);

                //从上到下渐变mask(1-0), 角色世界坐标在y=0的位置
                float height = input.positionWS.y - _CharaWorldSpaceOffset.y;
                height = height - _ES_HeightLerpTop;
                height = height + height;
                float heightLerp10 = smoothstep(0, 1, height);

                float heightMask = saturate(1 - heightLerp01 - heightLerp10);

                half3 heightBottomColor = heightLerp01 * _ES_HeightLerpBottomColor.xyz;
                half3 heightMiddleColor = heightMask.xxx * _ES_HeightLerpMiddleColor.xyz;
                heightMiddleColor = heightMiddleColor * _ES_HeightLerpMiddleColor.www;
                heightMiddleColor = heightBottomColor * _ES_HeightLerpBottomColor.www + heightMiddleColor;
                half3 heightTopColor = heightLerp10 * _ES_HeightLerpTopColor.xyz;
                heightTopColor = heightTopColor * _ES_HeightLerpTopColor.www + heightMiddleColor;
                heightTopColor = saturate(heightTopColor);

                color = heightTopColor * color;
                color = color + color;


                //bloom ---------------------------------------------------------
                #ifdef _USE_MATERIAL_VALUES_LUT

                    packuv = float3(rampLevel.x, 6, 7);
                    materialLUT.x = LOAD_TEXTURE2D(_MaterialValuesPackLUT, packuv.xy).z;
                    materialLUT2 = LOAD_TEXTURE2D(_MaterialValuesPackLUT, packuv.xz).xyz;
                    float bloomIntensity = materialLUT.x;
                    float3 bloomColor = materialLUT2;

                #else
                    float bloomIntensity = _mBloomIntensity0;
                    float3 bloomColor = 1;
                #endif
                color = color * (bloomIntensity * bloomColor + 1);
                //---------------------------------------------------------


                color = MixFog(color, inputData.fogCoord);

                #ifdef _TOON_HORN
                    float4 finalColor = half4(color, baseMap.a * _BaseColor.a);
                #else
                    float4 finalColor = half4(color, 1);
                #endif

                return finalColor;
            }
            ENDHLSL
        }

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

            #include "ToonOutlineCore.hlsl"
            ENDHLSL
        }

        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }

            ZWrite On
            ZTest LEqual

            HLSLPROGRAM
            #pragma prefer_hlslcc gles
            #pragma only_renderers gles gles3 glcore d3d11

            // Material Keywords
            #pragma shader_feature _ALPHATEST_ON
            #pragma shader_feature _SMOOTHNESS_TEXTURE_ALBEDO_CHANNEL_A

            // GPU Instancing
            #pragma multi_compile_instancing
            #pragma multi_compile _ DOTS_INSTANCING_ON

            #pragma vertex ShadowPassVertex
            #pragma fragment ShadowPassFragment

            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/CommonMaterial.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/SurfaceInput.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Shaders/ShadowCasterPass.hlsl"
            ENDHLSL
        }
    }
    CustomEditor "LcLShaderEditor.LcLShaderGUI"
}
