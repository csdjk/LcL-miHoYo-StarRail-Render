using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;

[ExecuteAlways]
public class ComputeTools : MonoBehaviour
{
    public Vector3 lightVector = new Vector3(0.0f, 0.43359f, 0.81641f);
    public Transform forwardTransform;
    public Matrix4x4 matrixM;
    private void OnEnable()
    {

        //根据光照向量计算旋转角度
        Quaternion rotation = Quaternion.LookRotation(lightVector);
        Vector3 eulerAngle = rotation.eulerAngles;
        Debug.Log("Euler Angle: " + eulerAngle);
        if (forwardTransform)
        {
            Debug.Log($"Forward {forwardTransform.forward}");
        }

        Matrix4x4 matrixM = new Matrix4x4(
                  new Vector4(-0.93316f, 0.00f, 0.35946f, 0.00f),
                  new Vector4(0.00f, 1.00f, 0.00f, 0.00f),
                  new Vector4(-0.35946f, 0.00f, -0.93316f, 0.00f),
                  new Vector4(0.00f, 0.00f, 0.00f, 1.00f)
              );


        //Sky
        Matrix4x4 hlslcc_mtx4x4unity_ObjectToWorld = new Matrix4x4(
        new Vector4(15.00f, 0.00f, 0.00f, 0.00f),
        new Vector4(0.00f, -1.78814E-06f, 15.00f, 0.00f),
        new Vector4(0.00f, -15.00f, -1.78814E-06f, 0.00f),
        new Vector4(-1.00f, -1.00f, -1.00f, 1.00f)
        );


        CalculateModelScaleRotationCenter(hlslcc_mtx4x4unity_ObjectToWorld);



        // 转换
        var b = 3.73205f;
        var fov = 2.0 * Mathf.Atan(1.0f / b) * Mathf.Rad2Deg;
        Debug.Log($"fov: {fov}");

    }


    private void CalculateModelScaleRotationCenter(Matrix4x4 matrixM)
    {

        // 获取模型的缩放值
        Vector3 scale = new Vector3(matrixM.GetColumn(0).magnitude, matrixM.GetColumn(1).magnitude, matrixM.GetColumn(2).magnitude);
        Debug.Log("Scale: " + scale);

        // 获取模型的旋转角度
        Quaternion rotation = matrixM.rotation;
        Vector3 eulerAngle = rotation.eulerAngles;
        Debug.Log("Euler Angle: " + eulerAngle);

        // 获取模型中心的世界坐标
        Vector3 modelCenterWorld = matrixM.GetColumn(3);
        Debug.Log("Model Center World: " + modelCenterWorld);
    }

}
