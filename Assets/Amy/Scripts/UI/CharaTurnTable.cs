using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

	//Oh, how the turns have tabled...
	public class CharaTurnTable : MonoBehaviour
	{

		float currentYaw = 0.0f;
		const float turnSpeed = 160.0f;

        private void OnEnable()
        {
			currentYaw = 0.0f;
        }

        private void OnDisable()
        {
			currentYaw = 0.0f;
        }

        // Start is called before the first frame update
        void Start()
	    {
	        
	    }
	
	    // Update is called once per frame
	    void Update()
	    {
			handleInput();

			transform.rotation = Quaternion.Euler(0f, currentYaw, 0f);
	    }

		void handleInput()
		{

			float h = Input.GetAxisRaw("Right Analog X");

            if (!GameManager.Instance.usingController && Input.GetMouseButton(1))
			{
                h = Input.GetAxisRaw("Mouse X");
            }

			if (Mathf.Abs(h) < 0.05f)
				return;

			currentYaw += h * turnSpeed * Time.unscaledDeltaTime;
		}
	}
}
