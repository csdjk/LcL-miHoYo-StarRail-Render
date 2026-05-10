# 崩坏：星穹铁道 角色 Shader 逆向分析

> 作者：LiChangLong  
> 逆向分析文档，基于 `Assets/Shaders/Actor/` 及相关 HLSL 文件

---

## 一、Shader 文件总览

| 文件 | 用途 |
|------|------|
| `Actor/Toon.shader` | 角色身体/头发主 Shader（复用，通过宏区分） |
| `Actor/ToonFace.shader` | 脸部专用 Shader（SDF面部阴影、眼睛特效） |
| `Actor/ToonOutlineCore.hlsl` | 轮廓线公共实现 |
| `Actor/ToonEyebrow.shader` | 眉毛透视专用 Shader |
| `Libraries/Node.hlsl` | 工具函数库（SSS、FlowMap、Normal混合等） |

---

## 二、贴图通道编码（LightMap / FaceMap）

### 身体 LightMap（RGBA 四通道复用）

```
R - Outline 宽度控制（轮廓线粗细 per-pixel 控制）
G - AO（环境光遮蔽，影响漫反射阴影强度）
B - Specular Mask（高光强度遮罩）
A - Ramp Level（8色阶材质 ID，区分皮肤/布料/金属等部位）
```

`mask.a * 8.0` 取整后得到 0~7 共 **8个材质分区**，每个分区可独立采样不同的 Ramp 行，实现"一张贴图区分多种材质光照响应"。

### 脸部 FaceMap（RGBA 四通道复用）

```
R - 眼睛区域 Mask（区分眼白/眼眸/眉毛等）
G - AO / 遮罩
B - 高光/鼻线强度
A - SDF 面部阴影贴图（核心！）
```

---

## 三、光照构成

### 3.1 漫反射：双 Ramp 多行采样

这是整套光照体系的核心骨架。

**原理：**

```hlsl
half NdotL = saturate(dot(normalWS, mainLight.direction));
half halfLambert = saturate(NdotL * 0.5 + 0.5);          // Half-Lambert
halfLambert = halfLambert * AO * shadowAO;                // AO 调制

half2 diffuseRampUV;
diffuseRampUV.x = shadowRamp < characterShadowFactor ? 1 : halfLambert2;   // 横向：光照强度
diffuseRampUV.y = (rampLevel * 2 + 1) * 0.0625;                            // 纵向：材质ID
```

- **暖 Ramp**（`_DiffuseRampMultiTex`）：晴天/主光源场景。
- **冷 Ramp**（`_DiffuseCoolRampMultiTex`）：阴天/室内场景。
- 两张 Ramp 通过 `_ES_CharacterToonRampMode` 做线性插值，支持室内外环境切换。
- Ramp 纹理纵向排列 8 行，每行对应一种材质 ID（皮肤/布料/金属等），通过 LightMap.A 索引。

**亮点：** 这套方案将"材质分区"与"光照响应曲线"解耦，美术可以独立调整每种材质的明暗过渡风格，无需修改代码。

---

### 3.2 Level Adjust（色阶调整系统）

在 Ramp 漫反射基础上，额外叠加了一套基于 `_ES_LevelHighLight / _ES_LevelMid / _ES_LevelShadow` 的三段色阶映射：

```hlsl
float2 lightLevel = float2(_ES_LevelHighLight, _ES_LevelMid) - float2(_ES_LevelMid, _ES_LevelShadow);

// 高光区映射
float3 rampDiffuse = (darkColor - _ES_LevelMid) / lightLevel.x;
rampDiffuse = rampDiffuse * 0.5 + 0.5;
// 阴影区映射
float3 rampDiffuse2 = (_ES_LevelMid - darkColor) / lightLevel.y;
```

皮肤部位 (`rampLevel == 0`) 与非皮肤部位分别使用 `_ES_LevelSkinLightColor` / `_ES_LevelHighLightColor` 做高光着色，实现"皮肤暖光、布料冷光"的风格分化。

---

### 3.3 高光（非 PBR Blinn-Phong 变体）

```hlsl
float specular = pow(max(NdotH, 0.001), specularShininess);
// 用 smoothstep 硬化高光边缘，形成卡通高光感
specular = smoothstep(invMaskZ - specularRoughness, invMaskZ + specularRoughness, specular);
```

- 用 LightMap.B 的**反值** (`invMaskZ = 1 - mask.z`) 作为高光阈值，B 越小高光越容易出现。
- `_SpecularRoughness` 控制 smoothstep 的软硬边，接近 0 时为锐利卡通高光，增大时过渡柔和。
- 支持 `_MaterialValuesPackLUT`（材质 LUT 贴图），可以对每种材质 ID 单独存储高光参数，比 Property 设置更灵活。

**发丝高光特殊处理：**

```hlsl
#ifdef _TOON_HAIR
    float specularShadow = _SpecularShadowOffset < shadowValue ? 1.0 : _SpecularShadowIntensity;
    albedo.rgb = albedo.rgb * specularShadow;  // 阴影面压暗头发底色
#endif
```

发丝在背光侧使用 `_SpecularShadowIntensity` 压暗，模拟头发半透明背光消散感。

---

### 3.4 Rim Light（深度边缘光）

这是整套 Shader 最具技术含量的部分之一。

**算法（基于深度图偏采样）：**

```hlsl
float depthSelf = Linear01Depth(depth, _ZBufferParams);
// 按深度自适应偏移宽度（近处细，远处宽）
float width = rimLightWidth / (depthSelf * _ProjectionParams.z + 3.0);

float2 offset = screenPos + float2(width + rimLightOffset.x, rimLightOffset.y);
float depthOffset = SampleDepthTexture(offset);

float depthDiff = depthOffset - depthSelf;
depthDiff = pow(max(depthDiff, 0.000001), _RimEdge);
depthDiff = smoothstep(0.0, 1.0, (depthDiff - 0.82) * 12.5);
```

- 向屏幕空间水平偏移采样深度图，深度差足够大则判定为边缘。
- 偏移方向由 `cross(viewDirWS, normalWS).y` 的符号决定，确保**边缘光始终打在轮廓正确的一侧**。
- 深度自适应：物体越近边缘光越细腻，越远越宽，配合 `_RimLightMode` 还可用 LightMap.R 调节宽度。

**优势对比传统法向量边缘光：** 深度边缘光不受模型法线扭曲影响，形状更稳定，对头发等复杂结构也能正确响应。

---

### 3.5 Rim Shadow（边缘暗影）

与 Rim Light 相对，用于模拟光线无法照射到的轮廓内侧阴影，增强体积感：

```hlsl
float rim = dot(viewDirVS_Offset, normalVS);
float rimShadow = pow(1 - rim, _RimShadowCt) * rimShadowWidth;
rimShadow = smoothstep(rimShadowFeather, 1, rimShadow);
rimShadowColor = lerp(1, rimShadowColor * 2, rimShadow * intensity);
```

- 在视线空间计算法线与视线的夹角，夹角越大（越到轮廓边缘）阴影越深。
- `_RimShadowOffset` 可以偏移判断方向，配合光源朝向创造不对称边缘暗影。

---

### 3.6 Fresnel（菲涅尔边缘色）

```hlsl
float fresnel = saturate((1 - abs(NdotV) - _FresnelBSI.x) / _FresnelBSI.y);
half3 fresnelColor = _FresnelColor.xyz * fresnel * _FresnelColorStrength;
```

标准菲涅尔，参数 `_FresnelBSI.x` 控制起始阈值，`_FresnelBSI.y` 控制过渡宽度，通常用于角色发丝/皮肤的轻微边缘光晕。

---

### 3.7 Emission（自发光）

```hlsl
half emissionFactor = (albedo.w > _EmissionThreshold) 
    ? (albedo.w - _EmissionThreshold) / (1 - _EmissionThreshold) 
    : 0;
half3 emissionColor = lerp(diffuseColor, albedo.rgb * _EmissionIntensity, emissionFactor);
```

用 BaseMap 的 **A 通道**同时承载两种信息：
- 当 Alpha > `_EmissionThreshold`：触发自发光效果。
- 其他时候：用于 Ramp 采样（部分情况）。

这是一种典型的"贴图通道复用"技巧，节省了一张贴图资源。

---

### 3.8 Height Lerp（高度渐变）

```hlsl
float heightLerp01 = 1 - smoothstep(worldOffsetY, worldOffsetY + _ES_HeightLerpBottom, positionWS.y);
float heightLerp10 = smoothstep(0, 1, (positionWS.y - _ES_HeightLerpTop) * 2);
float heightMask = saturate(1 - heightLerp01 - heightLerp10);  // 中间区域 mask

// 三段颜色混合：底部/中部/顶部
color = (bottomColor * bottomWeight + middleColor + topColor) * color;
color = color + color;  // ×2 亮度补偿
```

实现角色身体在世界空间 Y 轴方向上的三段颜色渐变，用于特殊 ES（活动特效）状态下的全身上色，如"冰封"、"腐化"等技能效果。

---

## 四、脸部 Shader 特殊处理

### 4.1 SDF 面部阴影

这是实现脸部光影效果最关键的技术：

```hlsl
// Vertex Shader 阶段预计算
float lightAtten = 1 - (dot(L.xz, forward.xz) * 0.5 + 0.5);
float filpU = sign(dot(L.xz, left.xz));  // 光源在角色左侧还是右侧
output.faceShadowUV.xy = input.uv * float2(filpU, 1);  // 水平镜像 UV

// Fragment Shader 阶段
float shaodwRamp = SampleFaceMap(faceShadowUV.xy).a;  // 采样 SDF 纹理
float faceShadow = SmoothValue(lightAtten + _ShadowOffset, _ShadowSmoothness, shaodwRamp);
```

- FaceMap.A 存储 SDF（有向距离场）阴影图，每个像素值代表该像素应在"光源水平角达到多少度时"进入阴影。
- 将光源水平角映射为 0~1 的 `lightAtten`，与 SDF 值比较得到干净的软阴影。
- 根据光源在角色左/右侧自动镜像 UV，确保阴影方向始终正确。

**优势：** 无论光源如何旋转，脸部阴影始终保持美术手绘的形状，避免了法线光照在脸部造成的"猪鼻子"、不自然阴影等问题。

---

### 4.2 鼻线（Nose Line）

```hlsl
viewDirWS.y *= 0.5;  // 压缩 Y 方向，使高光更扁
float NdotV2 = dot(normalWS, viewDirWS);
float specular = pow(NdotV2, _NoseLinePower * 8.0);
float noseLineMask = specular > 0.1 ? 1 : 0;
float3 noseColor = lerp(albedo.rgb, _NoseLineColor.rgb, noseLineMask);
```

用 NdotV（法线与视线点积）模拟鼻梁高光，通过 FaceMap.B 遮罩约束范围，仅在鼻梁区域出现。这是一种轻量级的卡通鼻线实现。

---

### 4.3 眼睛阴影（Eye Shadow）

```hlsl
float eyeShadow = smoothstep(_EyeShadowAngleMin - 0.36, _EyeShadowMaxAngle, UdotL);
// UdotL = dot(lightDir, upOS)：光源仰角判断
eyeShadow = lerp(1, eyeShadow * eye, eye);
```

当光源从高处往下照（`UdotL` 较大）时，眼睛区域进入眼帘阴影，模拟真实感受。

---

### 4.4 眉毛穿透（ToonEyebrow.shader）

```hlsl
// 使用 Multiply 混合模式：DstColor Zero
Blend DstColor Zero

// 视角倾斜时调整眉毛透明度
float3 viewOS = mul(UNITY_MATRIX_I_M, float4(viewWS, 0));
output.factor = dot(viewOS.xy, float2(0.276, 0.961));
color.a = saturate(factor + 0.25) * input.color.a;
```

眉毛网格层叠在脸部之上，通过 Multiply 混合实现"透过头发看眉毛"的效果。当视角偏斜时降低眉毛不透明度，避免穿帮。

---

## 五、轮廓线系统（ToonOutlineCore.hlsl）

### 5.1 米哈游方案（默认）

```hlsl
// 在视图空间将法线偏移（Z 固定为 -0.1，强制朝屏幕）
float3 viewNormal = mul(UNITY_MATRIX_IT_MV, tangentOS.xyz);
viewNormal.z = -0.1f;

// 根据相机距离自适应缩放
float dist = length(viewDir);
dist = smoothstep(_OutlineExtdStart, _OutlineExtdMax, dist);
dist = min(dist, 0.5) + 1.0;
offset = offset * dist;
```

- 使用切线（Tangent）而非法线作为描边方向，美术可以手动绘制切线向量来精确控制轮廓形状。
- `viewNormal.z = -0.1f` 将偏移向量强制轻微朝向屏幕，防止背面穿帮。
- 距离自适应：角色远离摄像机时轮廓线自动加宽，近距离时细腻。
- 用顶点色 `.w` 通道控制单顶点的轮廓线宽度权重。

### 5.2 轮廓线颜色

```hlsl
// 从 MaterialValuesPackLUT 按材质 ID 采样轮廓颜色
float3 outlineColor = LOAD_TEXTURE2D(_MaterialValuesPackLUT, float2(rampLevel, 2));

// 受光面轮廓线变亮，背光面变暗
float lambert = smoothstep(0, 1, NdotL * 6.6);
float darkenVal = lerp(1 - _ES_OutLineDarkenVal, 1, lambert);
outlineColor = outlineColor * darkenVal + lambert * _ES_OutLineLightedVal;
```

轮廓线颜色随光照动态变化，受光侧亮起，背光侧压暗，使轮廓线融入画面而不显得生硬。

---

## 六、MaterialValuesPackLUT（材质参数 LUT）

`_MaterialValuesPackLUT` 是一张特殊的二维查找表，**横轴 = 材质 ID（0~7），纵轴 = 参数类型**：

| 纵轴行 | 存储内容 |
|--------|---------|
| 0 | 高光颜色 (RGB) |
| 1 | 高光参数 (Shininess/Roughness/Intensity) |
| 2 | 轮廓线颜色 |
| 3 | Rim Light 颜色 |
| 4 | Rim Light 参数 (Width/Softness/Dark) |
| 5 | Rim Shadow 颜色 |
| 6 | Rim Shadow 参数 + Bloom 强度 |
| 7 | Bloom 颜色 |

**优势：** 所有材质光照参数集中在一张 LUT 中，美术只需调整这张 8×8 贴图，即可精确控制每种材质区域的光照表现，无需在材质 Inspector 中逐项调节，也便于在游戏运行时动态替换（不同皮肤、ES 状态）。

---

## 七、隐藏部位系统

```hlsl
int2 hideMask = int2(input.color.yx * float2(256.0, 256.0));
hideMask = int2(hideMask & _ShowPartID);
bool2 hidePart = (_HideCharaParts > 0, _HideNPCParts > 0);

// 隐藏时将顶点移到屏幕外
output.positionCS = hideMask.x > 0 ? positionCS : float4(-99, -99, -99, 1);
```

顶点色 `.yx` 通道以 `uint8` 格式存储部位掩码，通过位运算与 `_ShowPartID` 比对。需要隐藏时，将顶点的 `positionCS` 设为 (-99, -99, -99, 1) 使其离开裁切范围，而不是使用 `clip()`，**这样做的好处是完全不影响深度图写入，不会破坏 Rim Light 的深度计算**。

---

## 八、Bloom 集成

```hlsl
color = color * (bloomIntensity * bloomColor + 1);
```

Bloom 强度直接乘加到颜色，配合后处理 Bloom 效果。`bloomIntensity` 和 `bloomColor` 同样来自 MaterialValuesPackLUT，可以让特定材质区域（如发光金属、眼睛）发出强 Bloom 而皮肤不发光。

---

## 九、光照合成最终顺序（Body Shader）

```
BaseMap × BaseColor
    ↓
× Half-Lambert（AO 调制）
    ↓
Ramp 采样（暖/冷插值）
    ↓
Level Adjust（三段色阶调色）
    ↓
× shadowAttenuation
    ↓
× rimShadowColor（边缘暗影调制）
    ↓
+ specColor × albedo（卡通高光）
    ↓
+ emissionColor（自发光）
    ↓
× lightColor
    ↓
+ fresnelColor（菲涅尔边缘光）
    ↓
lerp rimLight（深度边缘光）
    ↓
× heightTopColor（高度渐变调色）
    ↓
× (bloomIntensity × bloomColor + 1)
    ↓
MixFog（雾效）
    ↓
最终输出
```

---

## 十、核心技术亮点总结

| # | 技术点 | 描述 |
|---|--------|------|
| 1 | **双 Ramp 多行采样** | 一张 Ramp 贴图支持 8 种材质区域、冷暖两套光照风格，高度灵活且效率高 |
| 2 | **SDF 面部阴影** | 基于 FaceMap.A 的有向距离场，确保脸部阴影形状始终符合美术设计 |
| 3 | **深度偏采样边缘光** | 不依赖法线，通过深度图差值检测轮廓，对任意几何形状都能正确工作 |
| 4 | **MaterialValuesPackLUT** | 二维查找表集中管理所有材质光照参数，支持运行时按材质 ID 动态覆盖 |
| 5 | **切线描边 + 距离自适应** | 美术可控的轮廓形状，配合距离缩放保持视觉一致性 |
| 6 | **顶点色部位掩码** | 用位运算实现高效的部位隐藏，且不破坏深度图 |
| 7 | **LightMap 四通道复用** | 单张贴图同时承载 AO/高光/轮廓/材质ID，极致节省贴图资源 |
| 8 | **BaseMap.A 双用途** | Alpha 通道同时编码自发光阈值，减少额外贴图采样 |
| 9 | **轮廓线动态光照响应** | 轮廓线颜色随主光源方向变化，受光侧亮起背光侧压暗，自然融入画面 |
| 10 | **眉毛视角透明度** | ToonEyebrow 利用 Multiply 混合 + 视角偏斜淡出，优雅处理眉毛穿透问题 |
