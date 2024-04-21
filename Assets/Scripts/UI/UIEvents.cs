using System.Collections;
using System.Collections.Generic;
using GameOldBoy.Rendering;
using TMPro;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.UI;

public class UIEvents : MonoBehaviour
{

    public Light directionalLight;
    public TMP_Text text;
    public TAAComponent taaComponent;
    public AudioSource music;
    private void OnEnable()
    {
    }

    /// <summary>
    /// 绕Y轴旋转灯光
    /// </summary>
    /// <param name="value"></param> <summary>
    public void RotationLight(float value)
    {
        if (directionalLight != null)
        {
            // var radian = Mathf.Deg2Rad * value;

            value = Mathf.Floor(value);
            directionalLight.transform.rotation = Quaternion.Euler(0, value, 0);
            text.text = value.ToString();
        }
    }


    public void OnBloomSwitch(bool value)
    {

        var stack = VolumeManager.instance.stack;
        var m_Bloom = stack?.GetComponent<Bloom>();
        m_Bloom.intensity.value = value ? 1 : 0;
        // m_Bloom.active = value;
    }


    public void OnTaaSwitch(bool value)
    {
        taaComponent.Enabled = value;
    }


    public void OnMusicSwitch(bool value)
    {
        music.mute = !value;
    }
}
