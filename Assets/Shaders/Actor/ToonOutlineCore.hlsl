#ifndef TOON_OUTLINE_INCLUDED
#define TOON_OUTLINE_INCLUDED

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"


struct Attributes
{
    float4 positionOS : POSITION;
    float2 uv : TEXCOORD0;
    float4 color : COLOR;
    float3 normalOS : NORMAL;
    float3 tangentOS : TANGENT;
};

struct Varyings
{
    float4 positionCS : SV_POSITION;
    float2 uv : TEXCOORD0;
    float4 color : COLOR;
    float3 normalWS : TEXCOORD1;
};


float GetCameraFOV()
{
    float t = unity_CameraProjection._m11;
    float Rad2Deg = 180 / 3.1415;
    float fov = atan(1.0f / t) * 2.0 * Rad2Deg;
    return fov;
}

float ApplyOutlineDistanceFadeOut(float inputMulFix)
{
    //make outline "fadeout" if character is too small in camera's view
    return saturate(inputMulFix);
}

float GetOutlineCameraFovAndDistanceFixMultiplier(float positionVS_Z)
{
    float cameraMulFix;

    if (IsPerspectiveProjection())
    {
        // Perspective camera case
        // keep outline similar width on screen accoss all camera distance
        cameraMulFix = abs(positionVS_Z);
        // can replace to a tonemap function if a smooth stop is needed
        cameraMulFix = ApplyOutlineDistanceFadeOut(cameraMulFix);
        // keep outline similar width on screen accoss all camera fov
        cameraMulFix *= GetCameraFOV();
    }
    else
    {
        float orthoSize = abs(unity_OrthoParams.y);
        orthoSize = ApplyOutlineDistanceFadeOut(orthoSize);
        cameraMulFix = orthoSize * 50; // 50 is a magic number to match perspective camera's outline width

    }
    return cameraMulFix * 0.00005; // mul a const to make return result = default normal expand amount WS

}

float3 TransformPositionWSToOutlinePositionWS(float3 positionWS, float positionVS_Z, float3 normalWS,
float outlineWidth)
{
    float outlineExpandAmount = outlineWidth * GetOutlineCameraFovAndDistanceFixMultiplier(positionVS_Z);

    #if defined(UNITY_STEREO_INSTANCING_ENABLED) || defined(UNITY_STEREO_MULTIVIEW_ENABLED) || defined(UNITY_STEREO_DOUBLE_WIDE_ENABLED)
        outlineExpandAmount *= 0.5;
    #endif

    return positionWS + normalWS * outlineExpandAmount;
}

// Useful for:
// -Hide ugly outline on face/eye
// -Make eyebrow render on top of hair
// -Solve ZFighting issue without moving geometry
float4 NiloGetNewClipPosWithZOffset(float4 originalPositionCS, float viewSpaceZOffsetAmount)
{
    if (IsPerspectiveProjection())
    {
        float2 ProjM_ZRow_ZW = UNITY_MATRIX_P[2].zw;
        float modifiedPositionVS_Z = -originalPositionCS.w + - viewSpaceZOffsetAmount; // push imaginary vertex
        float modifiedPositionCS_Z = modifiedPositionVS_Z * ProjM_ZRow_ZW[0] + ProjM_ZRow_ZW[1];
        originalPositionCS.z = modifiedPositionCS_Z * originalPositionCS.w / (-modifiedPositionVS_Z);
        // overwrite positionCS.z
        return originalPositionCS;
    }
    else
    {
        originalPositionCS.z += -viewSpaceZOffsetAmount / _ProjectionParams.z;
        // push imaginary vertex and overwrite positionCS.z
        return originalPositionCS;
    }
}

Varyings ToonOutlineVertex(Attributes input)
{
    Varyings output;
    //隐藏部位
    int2 hideMask = int2(input.color.yx * float2(256.0, 256.0));
    hideMask = int2(hideMask & _ShowPartID);
    bool2 hidePart = int4(0, 0, 0, 0) < int4(_HideCharaParts, _HideNPCParts, _HideCharaParts, _HideNPCParts).xy;
    hideMask.x = hidePart.x ? hideMask.x : (hidePart.y ? hideMask.y : 1);

    if (_UseSelfOutline == 1)
    {
        float width = input.color.w * _OutlineWidth * 0.3;
        input.positionOS.xyz += normalize(input.tangentOS) * width;
        output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
    }
    else
    {
        // https://github.com/ColinLeung-NiloCat/UnityURPToonLitShaderExample
        //---------------NiloCat-----------------
        VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS);
        float3 normalWS = TransformObjectToWorldNormal(input.tangentOS);
        // float outlineWidth = _OutlineScale * _OutlineWidth * input.color.w;
        float outlineWidth = _OutlineWidth * input.color.w;

        float3 positionWS = TransformPositionWSToOutlinePositionWS(vertexInput.positionWS, vertexInput.positionVS.z, normalWS, outlineWidth);
        output.positionCS = TransformWorldToHClip(positionWS);
        float offset = input.color.z * _OutlineOffset;
        output.positionCS = NiloGetNewClipPosWithZOffset(output.positionCS, offset);


        //---------------miHoYo-----------------
        // float3 viewNormal = mul((float3x3)UNITY_MATRIX_IT_MV, input.tangentOS.xyz);
        // viewNormal.z = -0.1f;
        // viewNormal = normalize(viewNormal);
        //
        // float3 positionVS = mul(UNITY_MATRIX_MV, float4(input.positionOS.xyz, 1));
        //
        // float offset = input.color.z * _OutlineOffset;
        // float offsetZ = positionVS.z - offset * 0.01;
        // offset = offsetZ / unity_CameraProjection[1].y;
        // offset = abs(offset) / _OutlineScale;
        // offset = 1 / rsqrt(offset);
        //
        // float outlineWidth = _OutlineScale * _OutlineWidth * input.color.w;
        // offset = offset * outlineWidth;
        //
        // VertexPositionInputs positionInputs = GetVertexPositionInputs(input.positionOS.xyz);
        // float3 viewDir = positionInputs.positionWS - GetCurrentViewPosition();
        // float dist = length(viewDir);
        //
        // dist = smoothstep(_OutlineExtdStart, _OutlineExtdMax, dist);
        //
        // dist = min(dist, 0.5);
        // dist = dist + 1.0;
        // offset = offset * dist;
        //
        // viewNormal = viewNormal * offset.xxx + float3(positionVS.xy, offsetZ);
        // output.positionCS = TransformWViewToHClip(viewNormal);

    }
    output.positionCS = hideMask.x > 0 ? output.positionCS : float4(-99, -99, -99, 1);


    output.uv = input.uv;
    output.color = input.color;

    VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normalOS);
    output.normalWS = normalInputs.normalWS;
    return output;
}

half4 ToonOutlineFragment(Varyings input) : SV_Target
{
    #ifdef _TOON_HAIR
        return half4(_OutlineColor0.rgb, 1);
    #endif

    #ifdef _USE_MATERIAL_VALUES_LUT
        float rampLevel = LOAD_TEXTURE2D(_LightMap, input.uv).w;
        rampLevel = floor(rampLevel * 8);
        float3 outlineColor = LOAD_TEXTURE2D(_MaterialValuesPackLUT, float2(rampLevel, 2));
    #else
        float3 outlineColor = _OutlineColor0.rgb;
    #endif

    Light light = GetMainLight();

    float3 normalWS = normalize(input.normalWS);
    float NdotL = dot(normalWS, light.direction);

    float lambert = smoothstep(0, 1, NdotL * 6.6);

    float darkenVal = lerp(1 - _ES_OutLineDarkenVal, 1, lambert);

    outlineColor = outlineColor * darkenVal + lambert * _ES_OutLineLightedVal;

    outlineColor = outlineColor * _OutlineColorIntensity;
    return half4(outlineColor, 1);
}
#endif
