using UnityEngine;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    public class EditorPoseBaker : MonoBehaviour
    {
        public AnimationClip poseClip;
        [Range(0f, 5f)] public float sampleTime = 0.1f;

        [ContextMenu("Bake Pose Now")]
        public void BakePose()
        {
            if (!poseClip)
            {
                Debug.LogWarning("Assign an AnimationClip to Pose Clip first!");
                return;
            }

            // SampleAnimation writes bone transforms directly into the scene without Preview revert
            poseClip.SampleAnimation(gameObject, sampleTime);

#if UNITY_EDITOR
            UnityEditor.EditorUtility.SetDirty(gameObject);
#endif
        }
    }
}
