using System.Collections.Generic;
using UnityEngine;
using UnityEngine.InputSystem;
using MEC;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

    public class PlayerHeartbeat : MonoBehaviour
    {
        [Header("Heartbeat Settings")]
        public float minRestDuration = 0.25f; // Fastest beat (high tension/warmup)
        public float maxRestDuration = 0.85f; // Slowest beat (subtle)

        // Frame accumulators
        private float targetIntensity = 0f;
        private float targetSpeed = 0f;

        // Smoothed values used by the coroutine
        private float currentIntensity = 0f;
        private float currentSpeed = 0f;

        private CoroutineHandle heartbeatHandle;

        void OnEnable()
        {
            heartbeatHandle = Timing.RunCoroutine(HeartbeatLoop());
        }

        void OnDisable()
        {
            Timing.KillCoroutines(heartbeatHandle);
            if (Gamepad.current != null)
                Gamepad.current.SetMotorSpeeds(0f, 0f);
        }

        /// <summary>
        /// Call this every frame from any active status effect or action warmup.
        /// </summary>
        public void RequestHeartbeat(float intensity, float speed = -1f)
        {
            // Default speed to match intensity if not explicitly provided
            if (speed < 0f) speed = intensity;

            targetIntensity = Mathf.Max(targetIntensity, Mathf.Clamp01(intensity));
            targetSpeed = Mathf.Max(targetSpeed, Mathf.Clamp01(speed));
        }

        void LateUpdate()
        {
            // Smoothly transition so sudden stops or starts feel organic
            currentIntensity = Mathf.MoveTowards(currentIntensity, targetIntensity, Time.deltaTime * 3f);
            currentSpeed = Mathf.MoveTowards(currentSpeed, targetSpeed, Time.deltaTime * 3f);

            // Reset targets for the next frame
            targetIntensity = 0f;
            targetSpeed = 0f;
        }

        IEnumerator<float> HeartbeatLoop()
        {
            while (true)
            {
                // Idle cleanly without sending zero-speed commands every frame
                if (currentIntensity <= 0.01f || Gamepad.current == null)
                {
                    if (Gamepad.current != null)
                        Gamepad.current.SetMotorSpeeds(0f, 0f);

                    yield return 0f; // Wait one frame
                    continue;
                }

                // "Lub"
                Gamepad.current.SetMotorSpeeds(0.65f * currentIntensity, 0.2f * currentIntensity);
                yield return Timing.WaitForSeconds(0.12f);

                // Short gap
                Gamepad.current.SetMotorSpeeds(0f, 0f);
                yield return Timing.WaitForSeconds(0.14f);

                // "Dub"
                Gamepad.current.SetMotorSpeeds(0.35f * currentIntensity, 0.5f * currentIntensity);
                yield return Timing.WaitForSeconds(0.10f);

                // Rest period scaled by speed
                Gamepad.current.SetMotorSpeeds(0f, 0f);
                float rest = Mathf.Lerp(maxRestDuration, minRestDuration, currentSpeed);
                yield return Timing.WaitForSeconds(rest);
            }
        }
    }

}
