using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using MEC;
using UnityEngine.UI;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

	public class SleepScreen : MonoBehaviour
	{

		public CoroutineHandle routineHandle;
		public Text nextDayText;

		// Start is called before the first frame update
		void Start()
	    {
			routineHandle = Timing.RunCoroutine(doSleepScene());
	    }



		IEnumerator<float> doSleepScene()
        {
			PlayerManager.Instance.setStoryFlag("PROLOGUE_DONE", true);

			yield return Timing.WaitForSeconds(4.0f);

			PlayerManager.Instance.advanceDay();

			PlayerManager.Instance.decidePlayerNPCLocation();

			yield return Timing.WaitForSeconds(2.0f);

			PlayerManager.Instance.wakeupScene(false);

		}
		

	}
}
