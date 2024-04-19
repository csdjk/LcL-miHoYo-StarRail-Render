using UnityEngine;
using UnityEditor;
using UnityEngine.UIElements;
using System;
using System.IO;
using UnityEditor.UIElements;

public class TextureConvertAssets : EditorWindow
{
    [MenuItem("Assets/LcLToonTools/Texture Convert Unity Assets", false, 0)]
    public static void ConvertTextureToAssets()
    {
        var textures = Selection.GetFiltered<Texture2D>(SelectionMode.Assets);
        foreach (var texture in textures)
        {
            var path = AssetDatabase.GetAssetPath(texture);
            var assetPath = Path.ChangeExtension(path, ".asset");

            var targetTexture = new Texture2D(texture.width, texture.height, TextureFormat.RGBAFloat, false, true);
            targetTexture.SetPixels(texture.GetPixels());
            targetTexture.Apply();


            AssetDatabase.DeleteAsset(assetPath);

            AssetDatabase.CreateAsset(targetTexture, assetPath);
            AssetDatabase.SaveAssets();
        }
    }
}