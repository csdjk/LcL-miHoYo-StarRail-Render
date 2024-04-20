using System.Collections;
using System.Collections.Generic;
using Unity.VisualScripting;
using UnityEngine;

[ExecuteAlways]
public class RimLightTools : MonoBehaviour
{
    public bool rimLightOn = false;
    public List<GameObject> ignoreObjects;
    //
    // public Color rimColor = Color.white;
    // [Range(0, 10)]
    // public float rimLightIntensity = 2.5f;
    // [Range(0, 10f)]
    // public float rimLightWidth = 1f;
    // [Range(0, 1)]
    // public float rimDark0 = 0.5f;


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
            if (ignoreObjects.Contains(item.gameObject))
            {
                continue;
            }

            item?.sharedMaterial.SetFloat("_DEPTH_RIM_LIGHT", rimLightOn ? 1 : 0);
            // item?.sharedMaterial.SetFloat("_RimLightWidth", rimLightWidth);
            // item?.sharedMaterial.SetColor("_RimLightColor", rimColor);
            // item?.sharedMaterial.SetFloat("_Rimintensity", rimLightIntensity);
            // item?.sharedMaterial.SetFloat("_RimDark0", rimDark0);
        }
    }
}