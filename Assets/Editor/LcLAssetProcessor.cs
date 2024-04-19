using UnityEngine;
using UnityEditor;
using UnityEngine.UI;
using System.Collections;
using System.IO;

public class LcLAssetProcessor : AssetPostprocessor
{
    private const int MAX_TEXTURE_SIZE_W = 4096;
    private const int MAX_TEXTURE_SIZE = 4096;
    private const int MAX_CUBE_MAP_SIZE = 4096;

    void OnPreprocessTexture()
    {
        TextureImporter texImporter = assetImporter as TextureImporter;
        var assetPath = assetImporter.assetPath;


        if (!assetPath.Contains("CommonRaw"))
        {
            return;
        }

        var fileName = Path.GetFileNameWithoutExtension(assetPath);

        // var haveAlpha = texImporter.DoesSourceTextureHaveAlpha();
        // texImporter.alphaSource = haveAlpha ? TextureImporterAlphaSource.FromInput : TextureImporterAlphaSource.None;
        // var androidSetting = texImporter.GetPlatformTextureSettings("Android");

        if (fileName.Contains("Ramp"))
        {
            texImporter.wrapMode = TextureWrapMode.Clamp;
            texImporter.sRGBTexture = true;
        }

        if (fileName.Contains("LightMap"))
        {
            texImporter.sRGBTexture = false;
        }

        if (fileName.Contains("Albedo"))
        {
            texImporter.sRGBTexture = true;
        }

        if (fileName.Contains("MaterialValuesPackLUT"))
        {
            texImporter.sRGBTexture = false;
            texImporter.wrapMode = TextureWrapMode.Clamp;
            texImporter.isReadable = true;
        }

        texImporter.mipmapEnabled = false;
        texImporter.maxTextureSize = MAX_TEXTURE_SIZE;
        texImporter.textureCompression = TextureImporterCompression.Uncompressed;


        // texImporter.SetPlatformTextureSettings(androidSetting);
        AssetDatabase.ImportAsset(assetPath);
        AssetDatabase.Refresh();
    }

    void OnPreprocessModel()
    {
        ModelImporter modelImporter = assetImporter as ModelImporter;
        var assetPath = modelImporter.assetPath;

        modelImporter.isReadable = false;
        // modelImporter.materialImportMode = ModelImporterMaterialImportMode.None;
        modelImporter.importAnimation = false;
        modelImporter.importConstraints = false;
    }
}