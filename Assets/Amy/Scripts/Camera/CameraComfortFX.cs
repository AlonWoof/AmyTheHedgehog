using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Rendering.PostProcessing;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

	public class CameraComfortFX : MonoBehaviour
	{
        PostProcessVolume vol;
        Player player;

		float desiredWeight = 0.0f;

        [Header("Tuning")]
        [SerializeField] private float blendSpeed = 3.5f;
        [SerializeField] private float critPulseSpeed = 4.5f;
        [SerializeField] private float critPulseAmount = 0.08f;

        // Start is called before the first frame update
        void Start()
	    {
            vol = GetComponentInChildren<PostProcessVolume>();

			if (vol)
				vol.weight = 0.0f;
        }
	
	    // Update is called once per frame
	    void Update()
	    {
			if (!vol)
				return;

			if(!player)
			{
				player = PlayerManager.Instance.getPlayer();

				if (!player)
					return;
			}

            PlayerStatus pStats = player.getStatus();
            float targetWeight = pStats.getDistressWeight();

            if (pStats.isCritComfort || pStats.checkStatusEffect(PlayerStatusFX.Scared))
            {
                targetWeight += Mathf.Sin(Time.unscaledTime * critPulseSpeed) * critPulseAmount;
                targetWeight = Mathf.Clamp01(targetWeight);
            }


            if (targetWeight > 0.005f || vol.weight > 0.005f)
            {
                if (!vol.enabled)
                    vol.enabled = true;

                vol.weight = Mathf.Lerp(vol.weight, targetWeight, Time.deltaTime * blendSpeed);

                if (vol.weight < 0.002f && targetWeight <= 0.005f)
                {
                    vol.weight = 0.0f;
                    vol.enabled = false;
                }
            }
        }
	}
}
