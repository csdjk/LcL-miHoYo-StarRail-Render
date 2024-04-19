using UnityEngine;
using UnityEditor;
using System.Collections.Generic;
using System;
using System;
using System.IO;

[Serializable]
[PreferBinarySerialization]
[CreateAssetMenu(menuName = "LcL/RenderData/TextureData")]
public class TextureData : ScriptableObject
{
    public Texture2D texture;
    public bool reset;


    public bool save;

    public List<Material> materials;
    public Vector4[] pixels;
    public Color[] colors;



    int kernelID;

    Texture2D m_TargetTexture;

    Texture2D targetTexture
    {
        get
        {
            if (m_TargetTexture == null)
            {
                m_TargetTexture = new Texture2D(texture.width, texture.height, TextureFormat.RGBAFloat, false, true);
            }
            return m_TargetTexture;
        }
    }


    private void OnValidate()
    {
        if (reset)
        {
            WriteData();
            reset = false;
            m_TargetTexture = null;
        }

        if (save)
        {
            SaveAsset();
            save = false;
        }
    }

    void WriteData()
    {
        // var colors = texture.GetPixels();
        colors = texture.GetPixels();
        pixels = new Vector4[colors.Length];
        for (int i = 0; i < colors.Length; i++)
        {
            pixels[i] = new Vector4(colors[i].r, colors[i].g, colors[i].b, colors[i].a);
            var color = colors[i];
            if (color.r > 1 || color.g > 1 || color.b > 1 || color.a > 1)
                Debug.Log($"Pixel: {colors[i]}");
        }
    }

    public void Init()
    {

        // Color[] colors = new Color[pixels.Length];
        // for (int i = 0; i < pixels.Length; i++)
        // {
        //     colors[i] = new Color(pixels[i].x, pixels[i].y, pixels[i].z, pixels[i].w);
        // }

        targetTexture.SetPixels(colors);
        targetTexture.Apply();
        foreach (var mat in materials)
        {
            mat.SetTexture("_MaterialValuesPackLUT", targetTexture);
        }
    }

    public void SaveAsset()
    {
#if UNITY_EDITOR
        var path = AssetDatabase.GetAssetPath(texture);
        var assetPath = Path.ChangeExtension(path, ".asset");

        var targetTexture = new Texture2D(texture.width, texture.height, TextureFormat.RGBAFloat, false, true);
        targetTexture.SetPixels(colors);
        targetTexture.Apply();


        AssetDatabase.DeleteAsset(assetPath);
        AssetDatabase.CreateAsset(targetTexture, assetPath);
        AssetDatabase.SaveAssets();
#endif
    }


}