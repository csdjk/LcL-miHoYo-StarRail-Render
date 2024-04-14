using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class SwitchActor : MonoBehaviour
{
    public ScrollRect scrollRect;
    public GameObject actorList;
    public Button[] buttons;

    void Start()
    {
        // Get all Button components in the children of the ScrollView
        buttons = scrollRect.content.GetComponentsInChildren<Button>();

        // Add a click event to each button
        foreach (Button button in buttons)
        {
            button.onClick.AddListener(() => OnButtonClick(button));
        }

        // Hide all actors
        foreach (Transform child in actorList.transform)
        {
            child.gameObject.SetActive(false);
        }

        if (buttons.Length > 0)
        {
            OnButtonClick(buttons[0]);
        }
    }

    void Update()
    {

    }

    private void OnButtonClick(Button button)
    {
        string actorName = button.name;
        Transform actorTransform = actorList.transform.Find(actorName);

        if (actorTransform != null)
        {
            GameObject actor = actorTransform.gameObject;

            // Disable all actors
            foreach (Transform child in actorList.transform)
            {
                child.gameObject.SetActive(false);
            }

            // Enable the selected actor
            actor.SetActive(true);
        }
        else
        {
            Debug.LogError("Actor not found: " + actorName);
        }

        foreach (Button btn in buttons)
        {
            Transform select = btn.transform.Find("select");
            Transform noSelect = btn.transform.Find("noSelect");

            if (select != null) select.gameObject.SetActive(false);
            if (noSelect != null) noSelect.gameObject.SetActive(true);
        }

        // Show 'select' and hide 'noSelect' for the clicked button
        Transform selectClicked = button.transform.Find("select");
        Transform noSelectClicked = button.transform.Find("noSelect");

        if (selectClicked != null) selectClicked.gameObject.SetActive(true);
        if (noSelectClicked != null) noSelectClicked.gameObject.SetActive(false);

        Debug.Log("Clicked button: " + button.name);
    }
}