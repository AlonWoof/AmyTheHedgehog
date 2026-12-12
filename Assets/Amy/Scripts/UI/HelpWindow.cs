using UnityEngine;
using UnityEngine.UI;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    public class HelpWindow : MonoBehaviour
    {
        public Image icon;
        public Text titleText;
        public Text bodyText;

        public void SetHelp(Sprite sprite, string title, string body)
        {
            if (icon != null)
            {
                icon.sprite = sprite;
                icon.enabled = (sprite != null);
            }

            if (titleText != null)
                titleText.text = title;

            if (bodyText != null)
                bodyText.text = body;
        }

        public void Clear()
        {
            SetHelp(null, "", "");
        }
    }
}
