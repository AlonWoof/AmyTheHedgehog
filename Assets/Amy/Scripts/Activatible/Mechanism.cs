using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using MEC;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

	public class Mechanism : MonoBehaviour
	{

		public bool useStoryFlag = false;
		public string storyFlag;
		public Animator mAnimator;

		public UnityEvent start_MechanismUnsolved;
		public UnityEvent start_MechanismSolved;

		public UnityEvent scene_MechanismTriggered;
		public UnityEvent scene_MechanismResult;

		public GameObject cam_triggered;
		public GameObject cam_result;

		public bool setPlayerNormalMode = false;

		public float cutsceneDelay = 0.0f;
		public float triggeredTime = 1.5f;
		public float resultTime = 3.0f;

		// Start is called before the first frame update
		void Start()
	    {

			if (storyFlag == "")
			{
				storyFlag = gameObject.name + gameObject.transform.position.x + gameObject.transform.rotation.y;
			}

			bool isSolved = false;

			if (useStoryFlag)
			{
				isSolved = PlayerManager.Instance.getStoryFlag(storyFlag);
			}

			if(isSolved)
            {
				start_MechanismSolved.Invoke();
            }
			else
            {
				start_MechanismUnsolved.Invoke();
            }
		}

	
	    // Update is called once per frame
	    void Update()
	    {
	        
	    }

		public void triggerMechanism()
        {
			if (GameManager.Instance.playerInputDisabled || GameManager.Instance.cutsceneMode || GameManager.Instance.gamePaused)
				return;

			Timing.RunCoroutine(doMechanismCutscene(), gameObject);

		}

		public IEnumerator<float> doMechanismCutscene()
        {

			if (useStoryFlag)
				PlayerManager.Instance.setStoryFlag(storyFlag, true);

			

			GameManager.Instance.disableInput();
			GameManager.Instance.cutsceneMode = true;
			yield return Timing.WaitForSeconds(cutsceneDelay);

			GameManager.Instance.changeCameraBlendMode(GameManager.blend_mode.slow);
			cam_result.SetActive(false);
			cam_triggered.SetActive(true);
			scene_MechanismTriggered.Invoke();

			yield return Timing.WaitForSeconds(triggeredTime);
			GameManager.Instance.changeCameraBlendMode(GameManager.blend_mode.instant);

			cam_result.SetActive(true);
			cam_triggered.SetActive(false);
			scene_MechanismResult.Invoke();

			yield return Timing.WaitForSeconds(resultTime);

			GameManager.Instance.changeCameraBlendMode(GameManager.blend_mode.instant);

			cam_result.SetActive(false);
			cam_triggered.SetActive(false);
			GameManager.Instance.enableInput();
			GameManager.Instance.cutsceneMode = false;

		}

	}
}
