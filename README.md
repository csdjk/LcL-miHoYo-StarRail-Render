# LcL-miHoYo-StarRail-Render

复刻"崩坏-星穹铁道"渲染

> Unity Version：2021.3.11f

> 过程中使用到的模型、贴图均来自miHoYo，个人仅用作学习使用。

简单复刻一下"崩坏-星穹铁道"的角色渲染。这里就用饮月君的模型吧。

先看看最终效果：
![1713767326889](image/README/1713767326889.png)

## 一：模型贴图分析

### VertexColor

![1713601377231](image/README/1713601377231.png)

### LightMap

![1712402086120](image/README/1712402086120.png)

|                       R                       | G                                                             |                       B                       | A                                                     |
| :--------------------------------------------: | ------------------------------------------------------------- | :--------------------------------------------: | ----------------------------------------------------- |
| ![1712402452750](image/README/1712402452750.png) | ![1712402524278](image/README/1712402524278.png)                | ![1712402556644](image/README/1712402556644.png) | ![1712402576458](image/README/1712402576458.png)        |
|               控制RimLightWidth               | 明暗阈值，类似AO，最终用于:<br />dot(halfLambert.xx, mask.yy) |              高光阈值,或者说范围              | 不同灰度区分不同部位，<br />进行Ramp的采样，共8个色阶 |

### MaterialValuesPackLUT

一张8x8的贴图，

用于控制不同区域的Specular Color、Intensity、Roughness、Shininess；RimLight的Color; 描边的颜色等等。

x根据LightMap的a通道区分不同区域，刚好对应上面提到的八个色阶。
y控制不同的功能。

![1712404126450](image/README/1712404126450.png)

具体分布如下:

![1712408583614](image/README/1712408583614.png)

采样结果大致如下, 只列举个别（太多了，懒得截图）：

![1712409428186](image/README/1712409428186.png)

### _DiffuseRampMultiTex

![1712410476262](image/README/1712410476262.png)
Ramp Texture，就是用LightMap.a 去区分采样。

还有_DiffuseCoolRampMultiTex也是一样，应该是用作冷色调（晚上）?
通过RampMode去lerp两张贴图。

### FaceMap

![1713586727255](image/README/1713586727255.png)

## 二：渲染还原

> 由于崩铁的场景还是走的延迟渲染，角色还是前向渲染，只不过角色的每个部位分了两个pass渲染，
> 第一遍简单计算了Ramp Diffuse光照，以及Rim Shadow Light，存入_GBufferA。
> 第二遍计算Shadow、Specular、Emission、Fresnel、Depth Rim Light、上下渐变颜色、Fog等。最后和_GBufferA混合得到最终颜色。

先就从Body的第一个Pass开始吧!

### Vertex Shader

首先看看Vertex Shader编译后的GLSL代码：

![1713601658723](image/README/1713601658723.png)

比较简单，都是一些常规的计算，如：uv、positionWS、normalWS等。
其中有一个比较Trick的地方（红框区域），通过顶点色的xy通道与_ShowPartID进行&位运算，计算出隐藏和显示部位的mask，判断是否隐藏。
说实话这里的trick真的很nice，通过这种方式控制就不用拆分模型，也不用通过alpha或者clip，避免了打断了earlyZ。缺点就是难理解，还有给美术写一套工具去绘制顶点色。

饮月模型不太容易看出来区别，关闭了该功能的，我也是后面用黄泉模型做测试的时候才发现这个问题。
![1713602844505](image/README/1713602844505.png)

至于如何通过GLSL看出来的？根据变量名和计算方式猜，如果不确定自己猜得对不对，可以手动写个简单的Shader，然后在Unity里手动编译成GLSL，验证一下。后面分析Fragment Shader时候会经常用到，虽然比较麻烦费精力但是熟悉后就很容易看出来某段GLSL代码是通过什么函数编译成的。（有点费眼睛！）

![1712457486913](image/README/1712457486913.png)

部分函数编译结果可以参考下这篇文章：[原神 shader 逆向常见函数反汇编等价 - 知乎 (zhihu.com)](https://zhuanlan.zhihu.com/p/653446400)

### Fragment Shader

#### RampLevel

![1712459542204](image/README/1712459542204.png)

首先就是采样了_LightMap，并计算了RampLevel，这里的rampLevel取值范围是[0,7]，后面还会继续计算：`diffuseRampUV.y = (rampLevel * 2 + 1) * 0.0625;` 此时的结果才作为最终的rampUV的y值，范围[0,1]，其实也可以直接拿_LightMap.a作为y去采样，这样做可能是为了容错更高？把某一个色阶范围的值都映射到一个固定的值。（至于为啥还做了一个判断是否非负数，这就不太清楚了。）

简单做一个函数分布图就可以很清晰分析出来：

![1712460506477](image/README/1712460506477.png)

#### ShadowMap

![1712460912906](image/README/1712460912906.png)

继续分析下面的代码，下一步的计算很容易看出来，也就是采样ShadowMap，计算Shadow Atten，这里略过了，就用URP自带就行。

#### HalfLambert、RampUV

![1712461550744](image/README/1712461550744.png)

后面紧接着就是计算LightDir，崩铁里用了很多类型灯光，有角色专用的CharacterLocalMainLight、有怪物的MonsterLight、还有自定义的Light...

我这里为了图方便就只用内置的平行光Light就行，

这里简单说下，根据GLSL可以推测出对应的HLSL函数，例如：

```c
    (u_xlat16_14.xyz = ((-u_xlat16_13.xyz) + _CustomMainLightDir.xyz));
    (u_xlat16_13.xyz = ((_CustomMainLightDir.www * u_xlat16_14.xyz) + u_xlat16_13.xyz));
```

其实就是对应HLSL中的Lerp，_CustomMainLightDir.www作为参数t，插值MainLightDir和CustomMainLightDir

```c
    u_xlat16_13 = lerp(u_xlat16_13, _CustomMainLightDir, _CustomMainLightDir.www)
```

还有后面的normalize，根据上面的vertexShader可以知道vs_TEXCOORD4就是viewDirWS，后面的计算其实就是计算normalize(viewDirWS)，normalWS也是类似，后面就不细说了。

normal通过判断facing取反，为后面披风和头发渲染背面。

后面就是计算NdotL、Half Lambert，其中halfLambert和LightMap.y做了以下运算：

```c
    float shadowAO = (mask.y + mask.y);
    halfLambert = dot(halfLambert.xx, shadowAO.xx);
    diffuseRampUV.x = halfLambert * 0.85 + 0.15;
```

结合上面计算的rampLevel，就有了采样_DiffuseRampMultiTex的uv坐标。采样结果如下:

![1712493264033](image/README/1712493264033.png)

#### LevelHighLight,LevelMid,LevelShadow

![1712492063088](image/README/1712492063088.png)

接着就是根据参数插值_DiffuseRampMultiTex和_DiffuseCoolRampMultiTex的采样结果。
通过rampLevel计算skinMask：`float skinMask = round(rampLevel);`。
skinMask:
![1712493089606](image/README/1712493089606.png)

然后分别计算了：SkinLightColor、SkinShadowColor、LevelHighLightColor、LevelShadowColor，
分别为：皮肤亮部颜色、皮肤暗部颜色、常规部位的亮部颜色、常规部位的暗部颜色。
通过skinMask插值即可，可以分别对亮部暗部调色。

#### RimShadowLight

![1712541225694](image/README/1712541225694.png)

这部分是计算RimShadowLight的，这部分比较简单，就是常规 `pow(NdotV)`，只不过是在View空间做的计算，并且对viewDirVS做了偏移。其中还用到了_MaterialValuesPackLUT贴图，作为_RimShadowColor、_RimShadowWidth、_RimShadowFeather

其中类似下面的计算其实就是 `pow(u_xlat16_13,_RimShadowCt)`编译而来：

```c
    (u_xlat16_13.x = log2(u_xlat16_13.x));
    (u_xlat16_13.x = (u_xlat16_13.x * _RimShadowCt));
    (u_xlat16_13.x = exp2(u_xlat16_13.x));
```

后面还有部分代码是计算HeatColor的，具体作用不太清楚，这里我也略过了。

至此第一个Pass算是完成了，效果如下：
![1712542628418](image/README/1712542628418.png)

#### Pass2

再来看看第二个Pass，VertexShader就不细说了，也是常规的一些计算，注意是positionWS，screenPos，viewDirWS，normalWS等。
FragmentShader的前面部分也不再说了，都是一些normalized vector和计算rampLevel等，和之前的pass类似，后面只说核心部分。

#### Specular

![1712544074360](image/README/1712544074360.png)

首先就是计算高光，采样_MaterialValuesPackLUT，代替SpecularColor、Roughness、Intensity、Shininess。
BlinnPhone的方式计算specular，然后和取反后的mask.z做smoothstep运算，风格化高光。

![1712545360606](image/README/1712545360606.png)

#### Emission

首先，albedo贴图中的a通道不单单是作为最终的透明通道那么简单，还用作了自发光的阈值计算。

也就是说只有a通道的值大于阈值的时候才会有自发光。并且还对albedo.a做了线性变换，范围[_EmissionThreshold,1]映射到[0,1]

```c
//Emission---------------------------------
half emissionThreshold = albedo.a - _EmissionThreshold;
half emissionThresholdInv = max(1 - _EmissionThreshold, 0.001);
half3 emissionFactor = saturate(emissionThreshold / emissionThresholdInv);
emissionFactor = _EmissionThreshold < albedo.a ? emissionFactor : 0;

half3 emissionColor = lerp(prevPassColor, albedo.xyz * _EmissionIntensity, emissionFactor);
//-----------------------------------------
```

#### FresnelColor

计算Fresnel Color，效果不太明显，这里不细说了。

```c
//Fresnel---------------------------------
float fresnel = 1 - abs(NdotV) - _FresnelBSI.x;
fresnel = fresnel / _FresnelBSI.y;
fresnel = saturate(fresnel);
half3 fresnelColor = _FresnelColor.xyz * fresnel * _FresnelColorStrength;
fresnelColor = max(fresnelColor, 0);
//-----------------------------------------
```

#### BlendColor

然后就是混合前面计算的Color，这里有两种混合方式，区别与饮月头上的角和身体。

```c
#ifdef _TOON_HORN
    //horn
    float3 color = (emissionColor * rimShadowColor + specColor) * lightColor + fresnelColor;
    color = _ES_AddColor.xyz * albedo.xyz + color;
#else
    //body
    float3 color = (specColor * albedo.xyz + emissionColor) * lightColor + fresnelColor.xyz;
    color = _ES_AddColor.xyz * albedo.xyz + color;
#endif
```

#### Depth Rim Light

原理可以参考这篇文章：[【JTRP】屏幕空间深度边缘光 Screen Space Depth Rimlight - 知乎 (zhihu.com)](https://zhuanlan.zhihu.com/p/139290492)

基于深度偏移的屏幕边缘光，原理比较简单，就是屏幕坐标沿着某一方向偏移，然后采样深度图，与当前像素深度做差值，在一定阈值范围内即为边缘光。
网上很多各式各样的教程，原理都差不多，主要区别在于屏幕坐标沿着什么方向偏移，以及是对视图空间深度(eyeDepth)做差值还是对01线性深度(01Depth)做差值。

![1713594976861](image/README/1713594976861.png)

崩铁的边缘光主要关键点：

- 通过mask.x控制Rim Light Width（偏移距离）。
- 通过cross(viewDirWS, normalWS).y控制屏幕坐标x偏移方向。
- 通过 `Width / (depthSelf * _ProjectionParams.z + 3.0);`矫正边缘光宽度。
- 对01Depth做差值，并且通过smoothstep平滑计算出rimMask。
- 采样_MaterialValuesPackLUT贴图，获取RimColor、RimEdgeSoftness、RimDark。
- 最后通过 `(1 - NdotV) * Luminance(rimColor) * ((shadowValue * rimDark - rimDark) + 1)`计算出rimMask。

其中shadowValue就是上面的 `dot(halfLambert, shadowAO)`，rimDark控制暗部强度。
总的来说就是边缘光也会受光照、视角、mask.y因素共同影响。

这里我做了一个优化，崩铁里采样了两次深度图，其实是没必要的，获取自身深度可以直接从 `input.positionCS.z`获取，而且这个也是经过透视矫正了的。减少一次深度图采样。

其实Rim Light的细节总的来说不止上面提到的这些，其中还计算了另一种类型的RimLight，通过_RimType0去插值。但是展示界面没有该效果，就没深究了。

![1713593543813](image/README/1713593543813.png)

#### 渐变

![1712547791128](image/README/1712547791128.png)

这部分如果不仔细看的话很容易忽略掉，在身体下半部分其实是有点渐变的，
这里分了三层：HeightLerpTopColor、HeightLerpMiddleColor、HeightLerpBottomColor分别控制上中下的颜色。
_CharaWorldSpaceOffset控制世界空间下的偏移量，_ES_HeightLerpTop和_ES_HeightLerpBottom分别控制上下部分的距离。

![1712548940021](image/README/1712548940021.png)

![1712628537749](image/README/1712628537749.png)

#### Bloom

![1712629750135](image/README/1712629750135.png)

崩铁还对角色单独做了Bloom控制，不细说了，比较简单。

最后就是计算Fog了，这部分也不去还原了，这里就用URP自带的Fog就行，反正展示界面也没啥雾。

#### Outline

关于描边这部分，崩铁里是用另外的模型专门渲染描边的，用的切线里存储的数据，最开始我以为切线里存储的是平滑后的法线，后面发现并不是，而且还原出来效果也不太理想，暂时不知道是哪个步骤出问题了。
后面懒得纠结了就采用了常规的平滑法线方式处理，在模型空间挤出描边。

![1713152739964](image/README/1713152739964.png)

Outline的Color计算，通过NdotL区分了暗部与亮部。

#### 披风、头发、角

个人猜测角色身体、披风、头发、角用的Shader应该都是通过一个，只不过是不同的变体。

披风有点不一样的地方在于关闭了背面剔除。并且根据facing的正反面翻转处理了法线以及uv，如果是反面，就用uv2。其他就一样了。

头发也和披风类似，需要渲染背面颜色，而且关闭_MaterialValuesPackLUT。

头上的角也有点区别，首先要开启半透明渲染，而且在Blend Color方式也不太一样：

```c
#ifdef _TOON_HORN
    //horn
    float3 color = (emissionColor * rimShadowColor + specColor) * lightColor + fresnelColor;
    color = _ES_AddColor.xyz * albedo.xyz + color;
#else
    //body
    float3 color = (specColor * albedo.xyz + emissionColor) * lightColor + fresnelColor.xyz;
    color = _ES_AddColor.xyz * albedo.xyz + color;
#endif
```

#### Face

脸部渲染和Body差别还是比较大的，应该和Body用的不是同一个Shader。

脸部大部分光照计算在第一个Pass，

主要是利用SDF ShadowMap计算脸部阴影，这块就不细说了，网上很多教程。
这里主要说下脸部的鼻线的计算，通过pow(NdotV,_NoseLinePower)*faceMap.z。

![1712633850145](image/README/1712633850145.png)

noseLineMask:
![1712634018576](image/README/1712634018576.png)

其实还有唇线的修复计算，但是我暂时没太看出来有什么用，也就没还原了，其他的和body也差不太多。

第二个Pass就是简单的采样了一下_GBufferA，然后判断FaceMap.x范围是否在[0.1,0.8]之间（也就是眼睛部分），增强下Bloom。

自此，一个较为完整的角色渲染基本完成了。最终效果如下：

![1712647120511](image/README/1712647120511.png)

### 角色展示界面渲染

先看看游戏PC端的截图效果把：
![1712648279927](image/README/1712648279927.png)

简单说下角色展示界面的还原，就不一一解析了。

#### Skybox

首先就是背景天空盒，说实话还挺复杂的，光是计算Perlin Noise就很大一串，把我看懵了，这里为了方便我就直接把GLSL转成HLSL来使用了，也不打算分析原理了，有点累...

还原出来的效果如下：

![1712648649295](image/README/1712648649295.png)

是不是感觉和游戏截图差距很大，别急，现在是没有开后处理（ColorGrading、Bloom）的效果，一步一步来。

#### 地板和天花板

崩铁角色展示界面里是用的平面反射，平面反射具体实现网上也非常多，这里就不赘述了。

除了实时的平面反射，地板也混合了静态的cubemap反射，通过绕Y轴旋转一定角度的视图空间的view向量去采样cubemap，然后和平面反射插值混合。

地面的投影：崩铁里是把三个方向的屏幕空间投影都渲染到同一张RT上，最后再采样这个RT叠上投影。为了方便简单我这里就直接用假的平面投影（PlanarShadow）模拟一下，具体原理看这里：

[使用顶点投射的方法制作实时阴影 - 知乎 (zhihu.com)](https://zhuanlan.zhihu.com/p/31504088)

至于其他细节，比如地面上的光圈、背后的烟雾、光晕特效都比较简单了，就细说了。

效果如下：

![1712651062198](image/README/1712651062198.png)

### 后处理

角色展示界面的后处理效果主要就是Bloom和ColorGrading。

#### Bloom

这里为了方便，关于后处理的部分是直接在URP源码基础上修改的。

首先第一个Pass还是常规的阈值提取，只不过算法和URP内置的不太一样，如下：

![1712651957007](image/README/1712651957007.png)

然后就是降采样，降采样过程中进行Box Blur。
接着升采样，升采样过程中进行Gauss Blur，并把结果都渲染到同一张RT上，
最后一个Pass就是叠加最后升采样的所有输出，结果就是最后的BloomTex。

最后升采样的输出RT：
![1712652485342](image/README/1712652485342.png)

我这里没有完全按照这种方式修改，升降采样过程中的Blur还是采用的URP的，只不过在最后阶段新增了一个Pass，用于合并最后升采样的结果。效果也差不了太多。

![1712652870627](image/README/1712652870627.png)
![1712652927772](image/README/1712652927772.png)

#### ColorGrading

终于到了最后的阶段，最后一个Pass主要的计算是：合成Bloom、LensFlare、LightenTex以及计算Vignette、ColorGrading。

由于是展示界面，所以实际计算也就只有Bloom和ColorGrading，这块没有什么特殊的，
ColorGrading采用的是Lut查找表的方式，这里我们就直接用"崩铁"调好的LutTexture即可。
Shader里的话可以直接调用URP内置的方法：`ApplyLut2D`。原理就不解释了，不然就太长了。

![1713769760356](image/README/1713769760356.png)

最后还有一步计算就是把线性空间转换到SRGB：`LinearToSRGB(color);`

至此终于结束了，眼睛都花了。

![1713603415277](image/README/1713603415277.png)
![1713603429029](image/README/1713603429029.png)
![1713603436186](image/README/1713603436186.png)

## 参考链接

[【星铁】截帧浅析 - 知乎 (zhihu.com)](https://zhuanlan.zhihu.com/p/646509757)
[【JTRP】屏幕空间深度边缘光 Screen Space Depth Rimlight - 知乎 (zhihu.com)](https://zhuanlan.zhihu.com/p/139290492)
[原神 shader 逆向常见函数反汇编等价 - 知乎 (zhihu.com)](https://zhuanlan.zhihu.com/p/653446400)
