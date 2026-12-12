using UnityEditor;
using UnityEngine;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    public static class SnapUIToIntEditor
    {
        [MenuItem("GameObject/UI/Snap RectTransforms to Int", false, 0)]
        public static void SnapSelectedUI()
        {
            GameObject selected = Selection.activeGameObject;
            if (selected == null)
            {
                Debug.LogWarning("Select a Canvas or UI root object first!");
                return;
            }

            RectTransform[] rects = selected.GetComponentsInChildren<RectTransform>(true);
            Undo.RecordObjects(rects, "Snap UI RectTransforms to Int");

            int count = 0;
            foreach (RectTransform rt in rects)
            {
                // Skip the root Canvas itself if Unity drives its size automatically
                if (rt.GetComponent<Canvas>() != null && rt.GetComponent<Canvas>().isRootCanvas)
                    continue;

                rt.anchoredPosition = new Vector2(
                    Mathf.Round(rt.anchoredPosition.x),
                    Mathf.Round(rt.anchoredPosition.y)
                );

                rt.sizeDelta = new Vector2(
                    Mathf.Round(rt.sizeDelta.x),
                    Mathf.Round(rt.sizeDelta.y)
                );

                rt.offsetMin = new Vector2(
                    Mathf.Round(rt.offsetMin.x),
                    Mathf.Round(rt.offsetMin.y)
                );

                rt.offsetMax = new Vector2(
                    Mathf.Round(rt.offsetMax.x),
                    Mathf.Round(rt.offsetMax.y)
                );

                EditorUtility.SetDirty(rt);
                count++;
            }

            Debug.Log($"Snapped {count} RectTransforms under '{selected.name}' to whole integers!");
        }

        [MenuItem("GameObject/UI/Snap RectTransforms to Int", true)]
        public static bool ValidateSnapSelectedUI()
        {
            return Selection.activeGameObject != null &&
                   Selection.activeGameObject.GetComponent<RectTransform>() != null;
        }
    }
}
