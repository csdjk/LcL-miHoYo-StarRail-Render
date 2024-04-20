using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

[ExecuteAlways]
public class Test : MonoBehaviour
{
    public Texture2D texture;

    private void OnEnable()
    {
        // if (computeShader == null || texture == null)
        // {
        //     Debug.LogError("Compute Shader or Texture is null");
        //     return;
        // }

        // for (int y = 0; y < texture.height; y++)
        // {
        //     for (int x = 0; x < texture.width; x++)
        //     {
        //         Color color = texture.GetPixel(x, y);
        //         if (color.r > 1 || color.g > 1 || color.b > 1 || color.a > 1)
        //             Debug.Log($"Pixel at ({x}, {y}): {color}");
        //     }
        // }

        // if (targetRT == null)
        // targetRT = new RenderTexture(texture.width, texture.height, 0);
        // targetRT.enableRandomWrite = true;
        // targetRT.format = RenderTextureFormat.ARGB64;
        // targetRT.Create();


        // 获取 Compute Shader 的内核 ID
        // kernelID = computeShader.FindKernel("CopyTexture");

        // // 设置 Compute Shader 的参数
        // computeShader.SetTexture(kernelID, "inputTexture", texture);
        // computeShader.SetTexture(kernelID, "outputTexture", targetRT);


    }

    private void Update()
    {
        // // 调用 Compute Shader
        // computeShader.Dispatch(kernelID, texture.width / 8, texture.height / 8, 1);

        // targetMat.SetTexture("_MaterialValuesPackLUT", targetRT);
    }
}