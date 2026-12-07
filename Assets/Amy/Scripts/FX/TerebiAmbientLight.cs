using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Video;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

    using UnityEngine;
    using UnityEngine.Video;

    namespace Amy
    {
        public class TerebiAmbientLight : MonoBehaviour
        {
            [Header("References")]
            public VideoPlayer videoPlayer;
            public Light terebiPointLight;
            public Television terebi;

            [Header("Light Settings")]
            [Range(0.1f, 20f)]
            public float smoothSpeed = 8f;
            [Range(0.5f, 3f)]
            public float saturationBoost = 1.35f;
            public float minBrightness = 0.25f;
            public float maxIntensity = 2.0f;

            [Header("Performance")]
            [Tooltip("How many times per second to sample the video frame")]
            public float sampleRate = 15f;

            private RenderTexture tinyRT;
            private Texture2D tinyTex;
            private Color targetColor = Color.black;
            private float nextSampleTime;

            private void Start()
            {
                // 4x4 RenderTexture with no depth buffer for ultra-fast GPU downsampling
                tinyRT = new RenderTexture(4, 4, 0, RenderTextureFormat.ARGB32);
                tinyRT.Create();
                tinyTex = new Texture2D(4, 4, TextureFormat.RGB24, false);
            }

            private void Update()
            {
                if (videoPlayer == null || terebiPointLight == null)
                    return;

                if (!videoPlayer.isPlaying || videoPlayer.texture == null || !terebi.isOn)
                {
                    terebiPointLight.intensity = Mathf.Lerp(terebiPointLight.intensity, 0f, Time.deltaTime * smoothSpeed);
                    return;
                }

                // Sample at a fixed rate (e.g., 15Hz) rather than every frame
                if (Time.time >= nextSampleTime)
                {
                    nextSampleTime = Time.time + (1f / sampleRate);
                    SampleVideoColor();
                }

                // Smoothly transition the light color and intensity
                terebiPointLight.color = Color.Lerp(terebiPointLight.color, targetColor, Time.deltaTime * smoothSpeed);

                // Scale light intensity based on how bright the current frame is
                float luminance = targetColor.grayscale;
                float desiredIntensity = Mathf.Lerp(minBrightness, maxIntensity, luminance);
                terebiPointLight.intensity = Mathf.Lerp(terebiPointLight.intensity, desiredIntensity, Time.deltaTime * smoothSpeed);
            }

            private void SampleVideoColor()
            {
                // Downsample the full video frame into the 4x4 RenderTexture on the GPU
                Graphics.Blit(videoPlayer.texture, tinyRT);

                RenderTexture prev = RenderTexture.active;
                RenderTexture.active = tinyRT;
                tinyTex.ReadPixels(new Rect(0, 0, 4, 4), 0, 0);
                tinyTex.Apply(false);
                RenderTexture.active = prev;

                Color32[] pixels = tinyTex.GetPixels32();
                float r = 0f, g = 0f, b = 0f;
                for (int i = 0; i < pixels.Length; i++)
                {
                    r += pixels[i].r;
                    g += pixels[i].g;
                    b += pixels[i].b;
                }

                float inv = 1f / (pixels.Length * 255f);
                Color avg = new Color(r * inv, g * inv, b * inv);

                // Slightly boost saturation so pastel/dark anime scenes cast rich, cozy room lighting
                Color.RGBToHSV(avg, out float h, out float s, out float v);
                s = Mathf.Clamp01(s * saturationBoost);
                v = Mathf.Max(v, 0.2f);
                targetColor = Color.HSVToRGB(h, s, v);
            }

            private void OnDestroy()
            {
                if (tinyRT != null) tinyRT.Release();
                if (tinyTex != null) Destroy(tinyTex);
            }
        }
    }

}
