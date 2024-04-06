# LcL-miHoYo-StarRail-Render

复刻"崩坏-星穹铁道"渲染

> Unity Version：2021.3.11f

> 过程中使用到的模型、贴图均来自miHoYo，个人仅用作学习使用。

简单复刻一下"崩坏-星穹铁道"的角色渲染。

**（注意不要暴露UID）**

这里就用饮月君的模型吧。

## 最终效果

直接先看看最终效果：

## 一：模型贴图分析

材质贴图的功能:

### LightMap

![1712402086120](image/README/1712402086120.png)

|                       R                       | G                                                             |                       B                       | A                                                     |
| :--------------------------------------------: | ------------------------------------------------------------- | :--------------------------------------------: | ----------------------------------------------------- |
| ![1712402452750](image/README/1712402452750.png) | ![1712402524278](image/README/1712402524278.png)                | ![1712402556644](image/README/1712402556644.png) | ![1712402576458](image/README/1712402576458.png)        |
|               控制RimLightWidth               | 明暗阈值，类似AO，最终用于:<br />dot(halfLambert.xx, mask.yy) |                  控制高光强度                  | 不同灰度区分不同部位，<br />进行Ramp的采样，共8个色阶 |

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

## _DiffuseRampMultiTex

![1712410476262](image/README/1712410476262.png)
Ramp Texture，就是用LightMap.a 去区分采样。

还有_DiffuseCoolRampMultiTex也是一样，应该是用作冷色调（晚上）?
通过RampMode去lerp两张贴图。

### FaceMap

R: Eye Mask
![1712409895391](image/README/1712409895391.png)

G: 暂时不知
![1712409736586](image/README/1712409736586.png)

B: 鼻线
![1712410106246](image/README/1712410106246.png)

A: Face Shadow SDF Texture

![1712410251059](image/README/1712410251059.png)

## 二：渲染管线分析

"崩坏-星穹铁道" 主要还是走延迟渲染，



## 三：Body还原
