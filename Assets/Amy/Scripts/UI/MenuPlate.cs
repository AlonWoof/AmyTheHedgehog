using UnityEngine;
using UnityEngine.UI;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    public class MenuPlate : MonoBehaviour
    {
        [Header("UI References")]
        public Image background;
        public Image icon;
        public Text labelText;
        public Text badgeText; // Optional: "x2" on ItemPage or "USE" on GearPage

        [Header("Optional State Visuals")]
        public CanvasGroup canvasGroup;

        public RectTransform Rect => (RectTransform)transform;

        public void SetEmpty(Sprite emptyBg = null)
        {
            if (background != null && emptyBg != null)
                background.sprite = emptyBg;

            if (icon != null)
                icon.enabled = false;

            if (labelText != null)
                labelText.text = "";

            if (badgeText != null)
                badgeText.gameObject.SetActive(false);

            if (canvasGroup != null)
                canvasGroup.alpha = 0.45f;
        }

        public void SetData(Sprite sprite, string label, string badge = null, bool isDimmed = false, Sprite normalBg = null, Color? plateTint = null)
        {
            if (background != null)
            {
                if (normalBg != null)
                    background.sprite = normalBg;

                background.color = plateTint ?? Color.white;
            }

            if (icon != null)
            {
                icon.sprite = sprite;
                icon.enabled = (sprite != null);
            }

            if (labelText != null)
                labelText.text = label;

            if (badgeText != null)
            {
                bool hasBadge = !string.IsNullOrEmpty(badge);
                badgeText.gameObject.SetActive(hasBadge);
                if (hasBadge)
                    badgeText.text = badge;
            }

            if (canvasGroup != null)
                canvasGroup.alpha = isDimmed ? 0.5f : 1f;
        }
    }
}
