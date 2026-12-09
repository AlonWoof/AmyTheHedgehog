using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

	public class AmyRoomToggles : MonoBehaviour
	{

		public GameObject hammer_PikoPiko;
		public GameObject slingshot;
		public GameObject magicCloth;
		public GameObject ukiwa;

		void disableAllProps()
		{
			hammer_PikoPiko.SetActive(false);
			slingshot.SetActive(false);
			magicCloth.SetActive(false);
			ukiwa.SetActive(false);
		}

		void refreshProps()
        {
			disableAllProps();

			if (PlayerManager.Instance.upgradeFlags.hasHammer)
				hammer_PikoPiko.SetActive(true);

			if (PlayerManager.Instance.upgradeFlags.hasSlingshot)
				slingshot.SetActive(true);

			if (PlayerManager.Instance.upgradeFlags.hasCloth)
				magicCloth.SetActive(true);

			if (PlayerManager.Instance.upgradeFlags.hasUkiwa)
				ukiwa.SetActive(true);
		}

		// Start is called before the first frame update
		void Start()
	    {
			disableAllProps();
			refreshProps();

		}
	
	    // Update is called once per frame
	    void Update()
	    {
	        
	    }


	}
}
