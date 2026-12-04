using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

	public class WaremeScreen : MonoBehaviour
	{

		float screenTimer = 3.0f;

	    // Start is called before the first frame update
	    void Start()
	    {
	        
	    }
	
	    // Update is called once per frame
	    void Update()
	    {
			if (screenTimer > 0.0f)
				screenTimer -= Time.deltaTime;
			else if (Input.GetButtonDown("Action") || Input.GetButtonDown("Pause"))
				GameManager.Instance.loadTitleScreen();

		}
	}
}
