using UnityEngine;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    public class MenuCursor : MonoBehaviour
    {
        public float glideSpeed = 24f;
        public Vector2 padding = Vector2.zero; // Extra width/height for outer glow border

        RectTransform rect;
        RectTransform targetPlate;

        void Awake()
        {
            rect = (RectTransform)transform;
            rect.pivot = new Vector2(0.5f, 0.5f);
        }

        Vector3 GetTargetCenter()
        {
            return targetPlate.TransformPoint(targetPlate.rect.center);
        }

        Vector2 GetTargetSize()
        {
            return targetPlate.rect.size + padding;
        }

        public void SnapTo(RectTransform target)
        {
            targetPlate = target;
            if (targetPlate == null)
                return;

            gameObject.SetActive(true);
            rect.position = GetTargetCenter();
            rect.sizeDelta = GetTargetSize();
        }

        public void MoveTo(RectTransform target)
        {
            targetPlate = target;
            if (targetPlate != null && !gameObject.activeSelf)
                SnapTo(targetPlate);
        }

        public void Hide()
        {
            targetPlate = null;
            gameObject.SetActive(false);
        }

        void Update()
        {
            if (targetPlate == null)
                return;

            float t = 1f - Mathf.Exp(-glideSpeed * Time.unscaledDeltaTime);
            rect.position = Vector3.Lerp(rect.position, GetTargetCenter(), t);
            rect.sizeDelta = Vector2.Lerp(rect.sizeDelta, GetTargetSize(), t);
        }
    }
}
