using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace Amy
{

    public class AirMeter : MonoBehaviour
    {
        
        public Image airMeter_circle;
        public CanvasGroup mCanvas;
        Player mPlayer;

        public Gradient colorGradient;

        // Start is called before the first frame update
        void Start()
        {

        }
        
        // Update is called once per frame
        void Update()
        {
           
            if(!mPlayer)
            {
                mPlayer = PlayerManager.Instance.getPlayer();
                return;
            }

            //Hide it for Cream since she shouldn't be submerged too long anyways
            if(PlayerManager.Instance.currentCharacter == PlayableCharacter.Cream)
            {
                mCanvas.alpha = Mathf.Lerp(mCanvas.alpha, 0.0f, Time.deltaTime * 16.0f);
                transform.localScale = Vector3.Lerp(transform.localScale, Vector3.one * 2.0f, Time.deltaTime * 8.0f);
                return;
            }

            float airFac = mPlayer.airLeft / mPlayer.calculateLungCapacity();

            if (mPlayer.airLeft >= mPlayer.calculateLungCapacity())
            {
                mCanvas.alpha = Mathf.Lerp(mCanvas.alpha, 0.0f, Time.deltaTime * 16.0f);
                transform.localScale = Vector3.Lerp(transform.localScale, Vector3.one * 2.0f, Time.deltaTime * 8.0f);
            }
            else
            {
                mCanvas.alpha = Mathf.Lerp(mCanvas.alpha, 1.0f, Time.deltaTime * 8.0f);



                float pulseOffset = 0.0f;

                if (airFac < 0.25f)
                {
                    // Sharp spike + flat pause (2.5 beats per second, Pow 4 gives a slightly punchier hold than 6)
                    float raw = Mathf.Max(0f, Mathf.Sin(Time.time * 2.5f * Mathf.PI * 2f));
                    float pulse = Mathf.Pow(raw, 4f);
                    pulseOffset = pulse * 0.30f;
                }

                transform.localScale = Vector3.Lerp(transform.localScale, Vector3.one + (Vector3.one * pulseOffset), Time.deltaTime * 16.0f);
            }


            airMeter_circle.fillAmount = airFac;
            airMeter_circle.color = colorGradient.Evaluate(airFac);
        }
        
        
    }
}