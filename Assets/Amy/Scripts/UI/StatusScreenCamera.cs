using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Rendering;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

    [RequireComponent(typeof(Camera))]
    public class StatusScreenCamera : MonoBehaviour
	{
        public Color studioAmbientColor = new Color(0.62f, 0.56f, 0.68f, 1.0f);

        Color savedAmbientColor;
        AmbientMode savedAmbientMode;

        private void OnPreCull()
        {
            savedAmbientMode = RenderSettings.ambientMode;
            savedAmbientColor = RenderSettings.ambientLight;

            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            RenderSettings.ambientLight = studioAmbientColor;
        }

        void OnPostRender()
        {
            RenderSettings.ambientMode = savedAmbientMode;
            RenderSettings.ambientLight = savedAmbientColor;
        }

        // Update is called once per frame
        void Update()
	    {
	        
	    }
	}
}
