using System.Collections;
using System.Collections.Generic;
using Unity.VisualScripting;
using UnityEngine;

[ExecuteAlways]
public class RimLightTools : MonoBehaviour
{
    public bool rimLightOn = false;
    [Range(0, 1)]
    public float rimLightIntensity = 1.0f;

    private readonly List<Renderer> s_RendererList = new List<Renderer>();

    void OnValidate()
    {
        OnEnable();
    }

    void OnEnable()
    {
        s_RendererList.Clear();
        GetComponentsInChildren<Renderer>(true, s_RendererList);
        foreach (var item in s_RendererList)
        {
            item?.sharedMaterial.SetFloat("_DEPTH_RIM_LIGHT", rimLightOn ? 1 : 0);
            item?.sharedMaterial.SetFloat("_RimLightIntensity", rimLightIntensity);
        }
    }
}