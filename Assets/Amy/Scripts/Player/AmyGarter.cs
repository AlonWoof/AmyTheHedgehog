using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

	public class AmyGarter : MonoBehaviour
	{
        public GameObject garterModel;


        // Update is called once per frame
        void Update()
        {
            if (!PlayerManager.Instance.upgradeFlags.hasLaceGarter)
            {
                garterModel.SetActive(false);
            }
            else
            {
                garterModel.SetActive(true);
            }
        }
	}
}
