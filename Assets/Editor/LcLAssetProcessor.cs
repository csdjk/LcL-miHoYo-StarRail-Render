using UnityEngine;
using UnityEditor;
using UnityEngine.UI;
using System.Collections;
using System.IO;

public class LcLAssetProcessor : AssetPostprocessor
{
    private const int MAX_TEXTURE_SIZE_W = 2048;
    private const int MAX_TEXTURE_SIZE = 512;
    private const int MAX_CUBE_MAP_SIZE = 1024;
    void OnPreprocessTexture()
    {
        TextureImporter texImporter = assetImporter as TextureImporter;
        var assetPath = assetImporter.assetPath;

        if (!assetPath.Contains("SceneRaw") && !assetPath.Contains("ActorModel") && !assetPath.Contains("Effect"))
        {
            return;
        }
        assetPath = Path.GetFileNameWithoutExtension(assetPath);

        var haveAlpha = texImporter.DoesSourceTextureHaveAlpha();
        texImporter.alphaSource = haveAlpha ? TextureImporterAlphaSource.FromInput : TextureImporterAlphaSource.None;

        var androidSetting = texImporter.GetPlatformTextureSettings("Android");
        var iosSetting = texImporter.GetPlatformTextureSettings("iPhone");

        var inputSize = texImporter.maxTextureSize;
        var androidInputSize = androidSetting.maxTextureSize;
        var iosInputSize = iosSetting.maxTextureSize;
        // 非白名单
        if (!assetPath.EndsWith("_W"))
        {
            androidSetting.overridden = true;
            androidSetting.maxTextureSize = Mathf.Min(MAX_TEXTURE_SIZE, androidSetting.maxTextureSize);

            iosSetting.maxTextureSize = Mathf.Min(MAX_TEXTURE_SIZE, iosSetting.maxTextureSize);

            if (androidSetting.format == TextureImporterFormat.ETC2_RGB4)
            {
                androidSetting.format = TextureImporterFormat.ETC2_RGB4;
                iosSetting.format = TextureImporterFormat.PVRTC_RGB4;
            }
            else if (androidSetting.format == TextureImporterFormat.ETC2_RGBA8)
            {
                androidSetting.format = TextureImporterFormat.ETC2_RGBA8;
                iosSetting.format = TextureImporterFormat.PVRTC_RGBA4;
            }
            else
            {
                androidSetting.format = haveAlpha ? TextureImporterFormat.ETC2_RGBA8 : TextureImporterFormat.ETC2_RGB4;
                iosSetting.format = haveAlpha ? TextureImporterFormat.PVRTC_RGBA4 : TextureImporterFormat.PVRTC_RGB4;
            }




            texImporter.isReadable = false;
            texImporter.mipmapEnabled = true;
            texImporter.filterMode = FilterMode.Bilinear;
            texImporter.maxTextureSize = androidSetting.maxTextureSize;
        }

        if (assetPath.EndsWith("_B"))
        {
            texImporter.sRGBTexture = true;
            androidSetting.format = haveAlpha ? TextureImporterFormat.ETC2_RGBA8 : androidSetting.format;
            iosSetting.format = haveAlpha ? TextureImporterFormat.PVRTC_RGBA4 : iosSetting.format;
        }
        else if (assetPath.EndsWith("_M"))
        {
            texImporter.sRGBTexture = false;
            androidSetting.format = haveAlpha ? TextureImporterFormat.ETC2_RGBA8 : androidSetting.format;
            iosSetting.format = haveAlpha ? TextureImporterFormat.PVRTC_RGBA4 : iosSetting.format;
        }
        else if (assetPath.EndsWith("_N"))
        {
            texImporter.textureType = TextureImporterType.NormalMap;
            androidSetting.format = TextureImporterFormat.ETC2_RGB4;
            iosSetting.format = TextureImporterFormat.PVRTC_RGB4;
        }
        // 高质量法线
        else if (assetPath.EndsWith("_NH"))
        {
            androidSetting.format = TextureImporterFormat.ETC2_RGB4;
            androidSetting.maxTextureSize = 1024;
            iosSetting.format = TextureImporterFormat.PVRTC_RGB4;
            iosSetting.maxTextureSize = 1024;
        }
        else if (assetPath.EndsWith("_HDR"))
        {
            var texSetting = new TextureImporterSettings();
            texImporter.ReadTextureSettings(texSetting);
            texSetting.cubemapConvolution = TextureImporterCubemapConvolution.None;
            texSetting.textureShape = TextureImporterShape.TextureCube;
            texSetting.filterMode = FilterMode.Bilinear;
            texImporter.SetTextureSettings(texSetting);
            texImporter.maxTextureSize = Mathf.Min(MAX_CUBE_MAP_SIZE, inputSize);

            androidSetting.maxTextureSize = Mathf.Min(MAX_CUBE_MAP_SIZE, androidInputSize);
            androidSetting.format = TextureImporterFormat.ETC2_RGB4;
            androidSetting.androidETC2FallbackOverride = AndroidETC2FallbackOverride.UseBuildSettings;

            iosSetting.maxTextureSize = Mathf.Min(MAX_CUBE_MAP_SIZE, iosInputSize);
            iosSetting.format = TextureImporterFormat.PVRTC_RGB4;
            iosSetting.textureCompression = TextureImporterCompression.Compressed;
        }
        // 白名单自定义
        else if (assetPath.EndsWith("_W"))
        {
            texImporter.maxTextureSize = Mathf.Min(MAX_TEXTURE_SIZE_W, texImporter.maxTextureSize);
            androidSetting.maxTextureSize = Mathf.Min(MAX_TEXTURE_SIZE_W, androidSetting.maxTextureSize);

            //  iosSetting = texImporter.GetPlatformTextureSettings("iPhone");
            iosSetting.maxTextureSize = Mathf.Min(MAX_TEXTURE_SIZE_W, iosSetting.maxTextureSize);

            texImporter.SetPlatformTextureSettings(androidSetting);
            texImporter.SetPlatformTextureSettings(iosSetting);
            AssetDatabase.ImportAsset(assetPath);
            AssetDatabase.Refresh();
            return;
        }

        androidSetting.maxTextureSize = Mathf.Min(MAX_TEXTURE_SIZE_W, androidSetting.maxTextureSize);
        iosSetting.maxTextureSize = Mathf.Min(MAX_TEXTURE_SIZE_W, iosSetting.maxTextureSize);
        texImporter.maxTextureSize = Mathf.Min(MAX_TEXTURE_SIZE_W, texImporter.maxTextureSize);
        texImporter.textureCompression = TextureImporterCompression.Compressed;

        texImporter.SetPlatformTextureSettings(androidSetting);
        texImporter.SetPlatformTextureSettings(iosSetting);
        AssetDatabase.ImportAsset(assetPath);
        AssetDatabase.Refresh();
    }

    void OnPreprocessModel()
    {
        ModelImporter modelImporter = assetImporter as ModelImporter;
        var assetPath = modelImporter.assetPath;
        // 非白名单(设置可读可写，文件名后面带"_W")
        if (!Path.GetFileNameWithoutExtension(assetPath).EndsWith("_W"))
        {
            modelImporter.isReadable = false;
        }
        modelImporter.isReadable = false;
        modelImporter.materialImportMode = ModelImporterMaterialImportMode.None;

        //人物动画
        if (assetPath.Contains("Animation") || assetPath.Contains("AnimCommon"))
        {
            return;
        }

        //人物换装部位
        if (assetPath.Contains("Player_Boy") || assetPath.Contains("Player_boy")
              || assetPath.Contains("Player_Girl") || assetPath.Contains("Player_girl")
              || assetPath.Contains("Player_Bone") || assetPath.Contains("Player_bone"))
        {
            modelImporter.animationType = ModelImporterAnimationType.Generic;
        }
        else if (!assetPath.Contains("Mesh"))
        {
            modelImporter.animationType = ModelImporterAnimationType.None;
        }
        modelImporter.importAnimation = false;
        modelImporter.importConstraints = false;
    }
}