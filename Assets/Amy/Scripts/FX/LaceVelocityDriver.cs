using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

    public class LaceVelocityDriver : MonoBehaviour
    {
        [Header("Target Renderer")]
        public Renderer laceRenderer;
        public int materialIndex = 0;

        [Header("Shader Property Names")]
        public string strengthProperty = "_FlutterStrength";
        public string speedProperty = "_WaveSpeed";

        [Header("Idle vs. Moving Values")]
        public float idleStrength = 0.003f;
        public float maxStrength = 0.012f;
        public float idleSpeed = 3.0f;
        public float maxSpeed = 10.0f;

        [Header("Response Tuning")]
        [Tooltip("World speed (units/sec) at which flutter reaches max values.")]
        public float maxReferenceSpeed = 8.0f;
        public float smoothTime = 0.15f;

        private MaterialPropertyBlock _propBlock;
        private int _strengthID;
        private int _speedID;

        private Vector3 _prevPosition;
        private float _currentFactor;
        private float _factorVelocity;

        void Awake()
        {
            if (laceRenderer == null)
                laceRenderer = GetComponent<Renderer>();

            _propBlock = new MaterialPropertyBlock();
            _strengthID = Shader.PropertyToID(strengthProperty);
            _speedID = Shader.PropertyToID(speedProperty);
            _prevPosition = transform.position;
        }

        void LateUpdate()
        {
            if (laceRenderer == null || Time.deltaTime <= 0f)
                return;

            // Measure actual world speed of the thigh/garter (works for CharacterController, Rigidbody, or animations)
            float worldSpeed = (transform.position - _prevPosition).magnitude / Time.deltaTime;
            _prevPosition = transform.position;

            float targetFactor = Mathf.Clamp01(worldSpeed / Mathf.Max(0.01f, maxReferenceSpeed));
            _currentFactor = Mathf.SmoothDamp(_currentFactor, targetFactor, ref _factorVelocity, smoothTime);

            float strength = Mathf.Lerp(idleStrength, maxStrength, _currentFactor);
            float speed = Mathf.Lerp(idleSpeed, maxSpeed, _currentFactor);


            laceRenderer.GetPropertyBlock(_propBlock, materialIndex);
            _propBlock.SetFloat(_strengthID, strength);
            _propBlock.SetFloat(_speedID, speed);
            laceRenderer.SetPropertyBlock(_propBlock, materialIndex);
        }
    }
}
