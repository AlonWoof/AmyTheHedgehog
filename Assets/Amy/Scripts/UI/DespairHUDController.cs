using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

    [RequireComponent(typeof(Image))]
    public class DespairHUDController : MonoBehaviour
	{

        [Header("Thresholds")]
        const float startCreepComfortRatio = 0.65f; // Starts creeping in below 65% Comfort
        const float smoothSpeed = 3.0f;

        Image overlayImage;
        Material runtimeMat;
        float currentCreep = 0f;

        static readonly int CreepAmountID = Shader.PropertyToID("_CreepAmount");

        // Start is called before the first frame update
        void Start()
	    {
            overlayImage = GetComponent<Image>();

            // Clone material so runtime edits never dirty the .mat asset on disk
            runtimeMat = Instantiate(overlayImage.material);
            overlayImage.material = runtimeMat;
            runtimeMat.SetFloat(CreepAmountID, 0f);
            overlayImage.enabled = false;
        }

        // Update is called once per frame
        void Update()
        {
            if (!PlayerManager.Instance) return;

            PlayerStatus status = PlayerManager.Instance.getCurrentPlayerStatus();
            float maxComfort = PlayerStatus.MAX_COMFORT;
            float comfortRatio = Mathf.Clamp01(status.currentComfort / maxComfort);

            // Maps 65% -> 0% Comfort into 0.0 -> 1.0 creep
            float targetCreep = Mathf.InverseLerp(startCreepComfortRatio, 0f, comfortRatio);

            // Extra dread spike if Scared status is active
            if (PlayerManager.Instance.getCurrentPlayerStatus().checkVibe(VibeType.Scary))
            {
                targetCreep = Mathf.Clamp01(targetCreep + 0.25f);
            }

            Debug.Log("ComfortRatio: " + comfortRatio);

            if (comfortRatio < startCreepComfortRatio)
                targetCreep *= 1.25f;

            currentCreep = Mathf.MoveTowards(currentCreep, targetCreep, Time.deltaTime * smoothSpeed);

            bool visible = currentCreep > 0.001f;
            if (overlayImage.enabled != visible)
                overlayImage.enabled = visible;

            if (visible)
                runtimeMat.SetFloat(CreepAmountID, currentCreep);
        }
    }
}
