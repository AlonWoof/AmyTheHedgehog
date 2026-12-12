using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using RootMotion.FinalIK;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

    public class ActorLookAtController : MonoBehaviour
    {
        public EyeTarget eyeLook;
        public LookAtIK headLook;

        public Transform overrideTransform;

        public bool lookingAtTarget = false;
        public bool eyeOnly = false;
        public bool useUnscaledTime = false;
        public Vector3 desiredLookAt = Vector3.zero;
        public float z_offset = 0.0f;

        Player player;

        float DeltaTime => useUnscaledTime
            ? Mathf.Min(Time.unscaledDeltaTime, 0.05f)
            : Time.deltaTime;

        // Start is called before the first frame update
        void Start()
        {
            eyeLook = GetComponentInChildren<EyeTarget>();
            headLook = GetComponentInChildren<LookAtIK>();
            player = GetComponent<Player>();
        }

        // Update is called once per frame
        void LateUpdate()
        {
            float dt = DeltaTime;

            if (overrideTransform)
            {
                desiredLookAt = overrideTransform.position;
            }

            if (Input.GetKey(KeyCode.L))
            {
                //eyeTarget.transform.position = GameManager.Instance.mainCamera.transform.position;
                desiredLookAt = GameManager.Instance.mainCamera.transform.position;
                lookingAtTarget = true;
            }

            bool suppressHeadLook = eyeOnly || IsInEyeOnlyPose();

            if (headLook)
            {
                if (!lookingAtTarget || suppressHeadLook)
                {
                    headLook.solver.headWeight = Mathf.Lerp(headLook.solver.headWeight, 0.0f, dt * 16.0f);
                }
                else
                {
                    headLook.solver.headWeight = Mathf.Lerp(headLook.solver.headWeight, 0.75f, dt * 16.0f);
                    headLook.solver.target.transform.position = Vector3.Lerp(headLook.solver.target.transform.position, desiredLookAt + (z_offset * Vector3.up), dt * 8.0f);
                }
            }

            if (!eyeLook)
                return;

            eyeLook.useUnscaledTime = useUnscaledTime;

            if (!lookingAtTarget)
            {
                eyeLook.overrideLook = false;
            }
            else
            {
                eyeLook.overrideLook = true;
                eyeLook.eyeTarget.transform.position = Vector3.Lerp(eyeLook.eyeTarget.transform.position, desiredLookAt + (z_offset * Vector3.up), dt * 16.0f);
            }
        }

        bool IsInEyeOnlyPose()
        {
            if (!player)
                return false;

            PlayerStatus pStats = player.getStatus();

            // Automatically suppress head IK during Idle_Horny (or add other status/state checks here)
            if (player.getStatus().checkStatusEffect(PlayerStatusFX.Horny))
                return true;

            return false;
        }
    }
}
