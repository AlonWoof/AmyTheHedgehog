using System;
using UnityEngine;
#if UNITY_EDITOR
using UnityEditor;
#endif

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    [Serializable]
    public class RoomWeatherPreset
    {
        public string weatherName;

        [Header("Sky & Fog")]
        public Material skybox;
        public Color fogColor = Color.white;

        [Header("Trilight Ambient")]
        public Color ambientSky = Color.white;
        public Color ambientEquator = Color.gray;
        public Color ambientGround = Color.gray;

        [Header("Window Sun Light (Optional)")]
        public Color sunColor = Color.white;
        public float sunIntensity = 1.0f;
        [Range(0f, 1f)] public float shadowStrength = 1.0f;

        [Header("Weather Objects (Optional)")]
        public GameObject[] activeObjects;
        public AudioClip ambientLoop;
    }

    public class RoomWeatherController : MonoBehaviour
    {
        [Header("Scene References")]
        public Light windowSunLight;
        public AudioSource weatherAudio;

        [Header("Presets (0 = Default Clear)")]
        public RoomWeatherPreset[] presets;

        [Header("Editor Preview (-1 = Off)")]
        public int previewIndex = -1;

        [Header("Special Date Override")]
        public int witchNightPresetIndex = -1;
        public bool forceWitchNight = false;

        void Start()
        {
            ApplyPreset(PickWeatherIndex());
        }

        int PickWeatherIndex()
        {
            if (presets == null || presets.Length == 0)
                return -1;

            DateTime now = DateTime.Now;
            bool isWitchNight = forceWitchNight
                || (now.Month == 4 && now.Day == 30)
                || (now.Month == 5 && now.Day == 1 && now.Hour < 6);

            if (isWitchNight && witchNightPresetIndex >= 0 && witchNightPresetIndex < presets.Length)
                return witchNightPresetIndex;

            int seed = PlayerManager.Instance != null
                ? PlayerManager.Instance.universeNumber ^ (PlayerManager.Instance.days * 7919)
                : now.DayOfYear;

            return Mathf.Abs(seed) % presets.Length;
        }

        public void ApplyPreset(int index)
        {
            if (presets == null || index < 0 || index >= presets.Length)
                return;

            for (int i = 0; i < presets.Length; i++)
            {
                if (presets[i] == null || presets[i].activeObjects == null)
                    continue;

                for (int j = 0; j < presets[i].activeObjects.Length; j++)
                {
                    if (presets[i].activeObjects[j] != null)
                        presets[i].activeObjects[j].SetActive(false);
                }
            }

            RoomWeatherPreset p = presets[index];

            if (p.skybox != null)
                RenderSettings.skybox = p.skybox;

            RenderSettings.fogColor = p.fogColor;
            RenderSettings.ambientSkyColor = p.ambientSky;
            RenderSettings.ambientEquatorColor = p.ambientEquator;
            RenderSettings.ambientGroundColor = p.ambientGround;

            if (windowSunLight != null)
            {
                windowSunLight.color = p.sunColor;
                windowSunLight.intensity = p.sunIntensity;
                windowSunLight.shadowStrength = p.shadowStrength;
                windowSunLight.enabled = p.sunIntensity > 0.001f;
            }

            if (p.activeObjects != null)
            {
                for (int i = 0; i < p.activeObjects.Length; i++)
                {
                    if (p.activeObjects[i] != null)
                        p.activeObjects[i].SetActive(true);
                }
            }

            if (weatherAudio != null)
            {
                weatherAudio.clip = p.ambientLoop;
                if (Application.isPlaying)
                {
                    if (p.ambientLoop != null)
                        weatherAudio.Play();
                    else
                        weatherAudio.Stop();
                }
            }
        }

#if UNITY_EDITOR
        void OnValidate()
        {
            if (Application.isPlaying || presets == null)
                return;

            if (previewIndex >= 0 && previewIndex < presets.Length)
            {
                EditorApplication.delayCall += () =>
                {
                    if (this != null && !Application.isPlaying && previewIndex >= 0 && previewIndex < presets.Length)
                    {
                        ApplyPreset(previewIndex);
                        SceneView.RepaintAll();
                    }
                };
            }
        }

        RoomWeatherPreset SnapshotCurrentScene(string defaultName, GameObject[] existingObjects)
        {
            RoomWeatherPreset p = new RoomWeatherPreset
            {
                weatherName = defaultName,
                skybox = RenderSettings.skybox,
                fogColor = RenderSettings.fogColor,
                ambientSky = RenderSettings.ambientSkyColor,
                ambientEquator = RenderSettings.ambientEquatorColor,
                ambientGround = RenderSettings.ambientGroundColor,
                activeObjects = existingObjects
            };

            if (windowSunLight != null)
            {
                p.sunColor = windowSunLight.color;
                p.sunIntensity = windowSunLight.intensity;
                p.shadowStrength = windowSunLight.shadowStrength;
            }

            if (weatherAudio != null)
                p.ambientLoop = weatherAudio.clip;

            return p;
        }

        [ContextMenu("Capture Current Room As New Preset")]
        void CaptureAsNewPreset()
        {
            Undo.RecordObject(this, "Capture Room Weather Preset");

            int oldLen = presets != null ? presets.Length : 0;
            RoomWeatherPreset[] next = new RoomWeatherPreset[oldLen + 1];
            for (int i = 0; i < oldLen; i++)
                next[i] = presets[i];

            next[oldLen] = SnapshotCurrentScene($"Preset_{oldLen}", null);
            presets = next;
            previewIndex = oldLen;

            EditorUtility.SetDirty(this);
        }

        [ContextMenu("Overwrite Selected Preview Preset")]
        void OverwritePreviewPreset()
        {
            if (presets == null || previewIndex < 0 || previewIndex >= presets.Length)
                return;

            Undo.RecordObject(this, "Overwrite Room Weather Preset");

            RoomWeatherPreset existing = presets[previewIndex];
            string label = existing != null && !string.IsNullOrEmpty(existing.weatherName)
                ? existing.weatherName
                : $"Preset_{previewIndex}";
            GameObject[] objs = existing != null ? existing.activeObjects : null;

            presets[previewIndex] = SnapshotCurrentScene(label, objs);
            EditorUtility.SetDirty(this);
        }
#endif
    }
}
