using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

	public class AmyGarter : MonoBehaviour
	{
        public GameObject garterModel;
        public GameObject garterKiraKiraFX;
        public Light garterGlowLight;

        public Renderer garterRenderer;
        private MaterialPropertyBlock _propBlock;
        private int _glowAmountID;

        float desiredGlow = 0.0f;
        float currentGlow = 0.0f;
        float stepRate = 3.0f;

        float lightMaxIntensity = 0.65f;

        private void Awake()
        {
            _propBlock = new MaterialPropertyBlock();
            _glowAmountID = Shader.PropertyToID("_GlowAmount");
        }

        // Update is called once per frame
        void Update()
        {

            if (!PlayerManager.Instance.upgradeFlags.hasLaceGarter)
            {
                garterKiraKiraFX.SetActive(false);
                garterModel.SetActive(false);
                desiredGlow = 0.0f;
                currentGlow = 0.0f;
            }
            else
            {
                garterModel.SetActive(true);
                updateGlowFX();
            }
        }

        void updateGlowFX()
        {
            PlayerStatus pStats = PlayerManager.Instance.getCurrentPlayerStatus();

            if(pStats.checkVibe(VibeType.Scary) || pStats.checkVibe(VibeType.Dark))
            {
                desiredGlow = 1.0f;
                garterKiraKiraFX.SetActive(true);
            }
            else
            {
                desiredGlow = 0.0f;
                garterKiraKiraFX.SetActive(false);
            }

            currentGlow = Mathf.MoveTowards(currentGlow, desiredGlow, Time.deltaTime * stepRate);

            float pulse = (desiredGlow > 0.0f) ? (1.0f + Mathf.Sin(Time.time * 4.0f) * 0.12f) : 1.0f;
            float finalGlow = currentGlow * pulse;

            garterGlowLight.intensity = finalGlow * lightMaxIntensity;

            for (int i = 0; i < garterRenderer.sharedMaterials.Length; i++)
            {
                garterRenderer.GetPropertyBlock(_propBlock, i);
                _propBlock.SetFloat(_glowAmountID, currentGlow);
                garterRenderer.SetPropertyBlock(_propBlock, i);
            }

        }
	}
}
