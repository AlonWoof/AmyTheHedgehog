using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace Amy
{

    

    public class HealthMeter : MonoBehaviour
    {

        Color amyComfortColorLight = new Color(0.9611923f, 0.5707546f, 1.0f);
        Color amyComfortColorDark = new Color(0.764151f, 0.2775453f, 0.5068116f);

        Color creamComfortColorLight = new Color(0.8823529f, 0.7887812f, 0.572549f);
        Color creamComfortColorDark = new Color(0.7647059f, 0.5031838f, 0.2784314f);

        public Image comfortBar;
        public Image comfortBarBG;
        public Image despairBar;
        public Image staminaBar;

        Material comfortBarMaterial;
        PlayableCharacter currentPlayable;

        // Start is called before the first frame update
        void Start()
        {
            currentPlayable = PlayerManager.Instance.currentCharacter;
            comfortBarMaterial = new Material(comfortBar.material); 
            comfortBar.material = comfortBarMaterial;
            updateColor();

        }

        void updateColor()
        {
            Color comfortColorLight = Color.white;
            Color comfortColorDark = Color.black;

            switch (currentPlayable)
            {
                case PlayableCharacter.Amy:
                    comfortColorLight = amyComfortColorLight;
                    comfortColorDark = amyComfortColorDark;
                    break;
                case PlayableCharacter.Cream:
                    comfortColorLight = creamComfortColorLight;
                    comfortColorDark = creamComfortColorDark;
                    break;
            }

            comfortBarMaterial.SetColor("_comfortColorLight", comfortColorLight);
            comfortBarMaterial.SetColor("_comfortColorDark", comfortColorDark);
        }

        // Update is called once per frame
        void Update()
        {

            PlayerStatus pstats = PlayerManager.Instance.getCurrentPlayerStatus();
            float rawDespair = (PlayerStatus.MAX_COMFORT - pstats.getMaxComfort()) / PlayerStatus.MAX_COMFORT;

            // Add ~0.06f overlap only when despair is active so tendrils bleed over the magenta bar
            float overlap = (rawDespair > 0.001f) ? 0.12f : 0.0f;
            float despairAmount = Mathf.Clamp01(rawDespair + overlap);

            float targetScale = (pstats.currentComfort / PlayerStatus.MAX_COMFORT);

            despairBar.transform.localScale = Vector3.Lerp(despairBar.transform.localScale, new Vector3(1, -despairAmount, 1), Time.deltaTime * 4.0f);
            comfortBar.transform.localScale = new Vector3(1, targetScale, 1);
            comfortBarBG.transform.localScale = Vector3.Lerp(comfortBarBG.transform.localScale, new Vector3(1, targetScale, 1), Time.deltaTime * 4.0f);


            targetScale = (pstats.currentMagic / pstats.maxMagic);

            staminaBar.transform.localScale = new Vector3(1, targetScale, 1);

            if(currentPlayable != PlayerManager.Instance.currentCharacter)
            {
                currentPlayable = PlayerManager.Instance.currentCharacter;
                updateColor();
            }
        }
    }
}