using UnityEditor;
using UnityEngine;
using UnityEngine.UI;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    public static class ScaleUITo1080pEditor
    {
        const float Factor = 2.4f;

        [MenuItem("GameObject/UI/Rescale 800x600 -> 1080p (Baked)", false, 2)]
        public static void RescaleBaked()
        {
            GameObject selected = Selection.activeGameObject;
            if (selected == null)
                return;

            Transform[] allTransforms = selected.GetComponentsInChildren<Transform>(true);
            RectTransform[] rects = selected.GetComponentsInChildren<RectTransform>(true);
            Text[] texts = selected.GetComponentsInChildren<Text>(true);

            Undo.RecordObjects(allTransforms, "Rescale UI Transforms to 1080p");
            Undo.RecordObjects(rects, "Rescale UI RectTransforms to 1080p");
            Undo.RecordObjects(texts, "Rescale UI Texts to 1080p");

            foreach (Transform t in allTransforms)
            {
                if (t is RectTransform)
                    continue;

                t.localPosition = new Vector3(
                    Mathf.Round(t.localPosition.x * Factor),
                    Mathf.Round(t.localPosition.y * Factor),
                    t.localPosition.z
                );
                EditorUtility.SetDirty(t);
            }

            foreach (RectTransform rt in rects)
            {
                rt.anchoredPosition = new Vector2(
                    Mathf.Round(rt.anchoredPosition.x * Factor),
                    Mathf.Round(rt.anchoredPosition.y * Factor)
                );

                float w = Mathf.Approximately(rt.anchorMin.x, rt.anchorMax.x)
                    ? Mathf.Round(rt.sizeDelta.x * Factor)
                    : rt.sizeDelta.x;

                float h = Mathf.Approximately(rt.anchorMin.y, rt.anchorMax.y)
                    ? Mathf.Round(rt.sizeDelta.y * Factor)
                    : rt.sizeDelta.y;

                rt.sizeDelta = new Vector2(w, h);
                EditorUtility.SetDirty(rt);
            }

            foreach (Text t in texts)
            {
                t.fontSize = Mathf.RoundToInt(t.fontSize * Factor);
                EditorUtility.SetDirty(t);
            }
        }
    }
}
