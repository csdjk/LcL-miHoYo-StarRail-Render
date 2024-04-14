using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine;
using UnityEditor;
using UnityEngine.UIElements;
using System;
using System.Linq;
using Unity.Mathematics;
using UnityEditor.UIElements;

public class SetMaterialPropertyWindow : EditorWindow
{
    [MenuItem("LcLToonTools/批量设置材质属性")]
    private static void ShowWindow()
    {
        var window = GetWindow<SetMaterialPropertyWindow>();
        window.titleContent = new GUIContent("批量设置材质属性");
        window.Show();
    }

    void OnEnable()
    {
    }

    public void CreateGUI()
    {
        VisualElement root = rootVisualElement;

        var label = new Label("Hello World!");
        root.Add(label);

        var materialField = new ObjectField("Material")
        {
            objectType = typeof(UnityEngine.Object), // 允许拖入 GameObject 或 Material
            allowSceneObjects = true // 允许拖入场景中的对象
        };
        materialField.RegisterValueChangedCallback(evt =>
        {
            if (evt.newValue is GameObject go)
            {
                var renderer = go.GetComponent<Renderer>();
                if (renderer != null)
                {
                    materialField.value = renderer.sharedMaterial;
                }
            }
        });
        root.Add(materialField);

        var textField = new TextField("PropertyField")
        {
            multiline = true,
            value = "Hello World"
        };

        var scrollView = new ScrollView();
        scrollView.Add(textField);
        root.Add(scrollView);

        var button = new Button(() => { SetMaterialProperty(materialField.value as Material, textField.value); })
        {
            text = "Set Material Property",
            style =
            {
                position = Position.Absolute,
                bottom = 10,
                left = 0,
                right = 0,
                height = 30
            }
        };
        root.Add(button);
    }

    private void SetMaterialProperty(Material materialFieldValue, string textFieldValue)
    {
        if (materialFieldValue == null)
        {
            Debug.LogError("Material is null");
            return;
        }

        var properties = ParseProperties(textFieldValue);
        foreach (var property in properties)
        {
            if (property.Value.type == "float4")
            {
                materialFieldValue.SetVector(property.Value.name,
                    new Vector4(property.Value.floatValues[0], property.Value.floatValues[1],
                        property.Value.floatValues[2], property.Value.floatValues[3]));
            }
            else if (property.Value.type == "float")
            {
                materialFieldValue.SetFloat(property.Value.name, property.Value.floatValues[0]);
            }

            Debug.Log($"Set {property.Value.name} : {string.Join(',', property.Value.floatValues)}");
        }
    }

    public struct Property
    {
        public string name;
        public float[] floatValues;
        public string type;
    }

    public static Dictionary<string, Property> ParseProperties(string propertiesText)
    {
        var properties = new Dictionary<string, Property>();

        var lines = propertiesText.Split(new[] { '\n' }, StringSplitOptions.RemoveEmptyEntries);
        foreach (var line in lines)
        {
            var parts = line.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
            if (parts.Length < 3) continue;
            var propertyName = parts[0];

            // if (propertyName.Contains("UnusedX") || propertyName.Contains("hlslcc")) continue;
            propertyName = propertyName.Replace("Xhlslcc_UnusedX", "");

            var propertyType = parts[^1].TrimEnd('\r');
            string propertyValue;
            if (parts.Length > 3 && int.TryParse(parts[^2], out _))
            {
                // 如果 parts 的长度大于 3，并且倒数第二个值是 int 类型，那么跳过倒数第二个值
                propertyValue = string.Join(" ", parts.Skip(1).Take(parts.Length - 3));
            }
            else
            {
                // 否则，只取除了第一个和最后一个值之外的值
                propertyValue = string.Join(" ", parts.Skip(1).Take(parts.Length - 2));
            }

            float[] propertyFloatValues = propertyValue.Split(',').Select(float.Parse).ToArray();

            var property = new Property
            {
                name = propertyName,
                floatValues = propertyFloatValues,
                type = propertyType
            };

            properties[propertyName] = property;
        }

        return properties;
    }
}