using System.Collections;
using System.Collections.Generic;
using Unity.VisualScripting;
using UnityEngine;

[ExecuteAlways]
public class CameraController : MonoBehaviour
{
    public float speed = 10.0f;
    public float rotationSpeed = 50.0f;
    public Transform rotateObject;
    // public Transform rotationPoint;

    public GameObject cameraPosGo;
    public List<Vector3> cameraPosList = new List<Vector3>();

    private List<Vector3> cameraPosViewList = new List<Vector3>();
    private int currentStage = 0;

#if UNITY_EDITOR
    void OnValidate()
    {
        if (cameraPosGo != null)
        {
            cameraPosList.Clear();
            foreach (Transform camera in cameraPosGo.transform)
            {
                cameraPosList.Add(camera.position);
            }
        }
    }
#endif


    void Start()
    {
        cameraPosViewList.Clear();
        for (int i = 0; i < cameraPosList.Count; i++)
        {
            cameraPosViewList.Add(transform.InverseTransformPoint(cameraPosList[i]));
        }

        transform.position = cameraPosList[currentStage];
        currentPos = transform.position;
        targetPosition = currentPos;
    }

    private Vector3 currentPos;
    private Vector3 targetPosition;
    float t = 0;

    void Update()
    {
        if (!Application.isPlaying)
        {
            return;
        }

        if (UnityEngine.EventSystems.EventSystem.current.IsPointerOverGameObject())
        {
            return;
        }

        float scrollData = Input.GetAxis("Mouse ScrollWheel");


        var prevStage = currentStage;
        if (scrollData > 0f)
        {
            currentStage = Mathf.Min(currentStage + 1, cameraPosViewList.Count - 1);
        }
        else if (scrollData < 0f)
        {
            currentStage = Mathf.Max(currentStage - 1, 0);
        }

        if (scrollData != 0)
        {
            transform.position = targetPosition;
            t = 0;
            var dir = cameraPosViewList[currentStage] - cameraPosViewList[prevStage];
            dir = transform.TransformDirection(dir);
            targetPosition = transform.position + dir;
        }

        t += Time.deltaTime * speed;
        t = Mathf.Clamp01(t);

        if (Input.GetMouseButton(0))
        {
            float horizontalInput = Input.GetAxis("Mouse X");
            // transform.RotateAround(rotationPoint.position, Vector3.up, horizontalInput * Time.deltaTime * rotationSpeed);
            rotateObject.Rotate(Vector3.up, horizontalInput * Time.deltaTime * rotationSpeed);
            targetPosition = transform.position;
        }
        else
        {
            transform.position = Vector3.Lerp(transform.position, targetPosition, Time.deltaTime * speed);
        }
    }
}