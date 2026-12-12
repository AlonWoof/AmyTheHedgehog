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
        const float InvFactor = 1f / 2.4f;

        [MenuItem("GameObject/UI/Undo Old Unguarded 2.4x Pass", false, 1)]
        public static void UndoOldPass()
        {
            GameObject selected = Selection.activeGameObject;
            if (selected == null)
                return;

            RectTransform[] rects = selected.GetComponentsInChildren<RectTransform>(true);
            Text[] texts = selected.GetComponentsInChildren<Text>(true);

            Undo.RecordObjects(rects, "Undo 2.4x UI RectTransforms");
            Undo.RecordObjects(texts, "Undo 2.4x UI Texts");

            foreach (RectTransform rt in rects)
            {
                rt.anchoredPosition = new Vector2(
                    Mathf.Round(rt.anchoredPosition.x * InvFactor),
                    Mathf.Round(rt.anchoredPosition.y * InvFactor)
                );
                rt.sizeDelta = new Vector2(
                    Mathf.Round(rt.sizeDelta.x * InvFactor),
                    Mathf.Round(rt.sizeDelta.y * InvFactor)
                );
                EditorUtility.SetDirty(rt);
            }

            foreach (Text t in texts)
            {
                t.fontSize = Mathf.RoundToInt(t.fontSize * InvFactor);
                EditorUtility.SetDirty(t);
            }
        }
    }
}
