using System.Collections;
using System.Collections.Generic;
using Unity.VisualScripting;
using UnityEngine;

[ExecuteAlways]
public class MaterialLut : MonoBehaviour
{
    public TextureData textureData;

    void OnEnable()
    {
        textureData?.Init();
    }

    // private void Update() {
    //     textureData?.Init();
    // }
}