using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

	public class PlayerBasicMove : PlayerMode
	{

		public float idleCounter = 0.0f;
		public float groundedTimer = 0.0f;
        public float rubbingTimer = 0.0f;


        const float rubbingTameStartTime = 1.15f;
        const float rubbingTameMaxTime = 5.0f;
        const float rubbingTameFastTime = 3.0f;
        const float rubbingTameScaredTime = 6.0f;

        public GameObject dbg_safePos;

	    // Start is called before the first frame update
	    void Start()
	    {
			getBaseComponents();

			dbg_safePos = new GameObject("SafeSphere");

		}

        private void OnEnable()
        {
			getBaseComponents();

			if (mPlayer.currentMode != PlayerModes.NORMAL)
            {
				enabled = false;
				return;
            }

			idleCounter = 0.0f;

			//Fix for falling start
			if(!mPlayer.isOnGround)
            {
				mAnimator.Play("Airborne");
            }
        }

        // Update is called once per frame
        void Update()
	    {

			if (GameManager.Instance.gamePaused || PlayerManager.Instance.itemMenuOpen)
				return;

			handleInput();
			mPlayer.checkStickPower();
			mPlayer.CalcSlope();
			mPlayer.checkForJump();
			


			if (mPlayer.mChara == PlayableCharacter.Amy)
			{
				mPlayer.checkForGroundAttack();
				mPlayer.checkForRunningGroundAttack();
				mPlayer.checkForHammerJump();
				mPlayer.checkForAirAttack();
				mPlayer.checkForSlingshot();
				
			}

			if(mPlayer.mChara == PlayableCharacter.Cream)
            {
				mPlayer.checkForFlying();
				mPlayer.checkForEarSpinAttack();
				mPlayer.checkForButtSlamAttack();
			}
		}

        private void FixedUpdate()
        {
			if (GameManager.Instance.gamePaused || PlayerManager.Instance.itemMenuOpen)
				return;

			mPlayer.CalcVerticalVelocity();
			mPlayer.applyFriction();
			mPlayer.updatePosition();
			mPlayer.updateRotation();
		}

        private void LateUpdate()
        {
			if (GameManager.Instance.gamePaused || PlayerManager.Instance.itemMenuOpen)
				return;

			mPlayer.checkIfUnderwater();


			idleCounter += Time.deltaTime;
			groundedTimer += Time.deltaTime;

			if (mPlayer.acceleration.magnitude > 0.01f)
			{
				idleCounter = 0.0f;
                rubbingTimer = 0.0f;

            }

			if (!mPlayer.isOnGround || mPlayer.isSliding)
				idleCounter = 0.0f;


			if (!mPlayer.isOnGround)
				groundedTimer = 0.0f;
		}



        void handleInput()
        {
			if (GameManager.Instance.playerInputDisabled)
				return;

			if (GameManager.Instance.gamePaused || PlayerManager.Instance.itemMenuOpen)
				return;

			if (groundedTimer > 5.0f)
			{
				if (Physics.Linecast(transform.position + Vector3.up, transform.position - Vector3.up * 3.0f, mPlayer.mColMask))
				{
					mPlayer.lastSafeGroundPosition = transform.position;
					dbg_safePos.transform.position = mPlayer.lastSafeGroundPosition;

				}
			}

			if(idleCounter > 0.5f)
            {
				if (Input.GetButtonDown("View"))
				{
					mPlayer.changeCurrentMode(PlayerModes.FIRSTPERSON);
				}
			}


            if (mPlayer.areaDetector.closestActivatible == null && Input.GetButton("Action"))
            {
                rubbingTimer += Time.deltaTime;

                PlayerStatus pStats = mPlayer.getStatus();
                float activeMaxTime = rubbingTameMaxTime;

                if (pStats.checkStatusEffect(PlayerStatusFX.Horny))
                    activeMaxTime = rubbingTameFastTime;
                else if (pStats.checkStatusEffect(PlayerStatusFX.Scared))
                    activeMaxTime = rubbingTameScaredTime;

                if (rubbingTimer >= rubbingTameStartTime)
                {
                    float dokidokiRate = Mathf.InverseLerp(rubbingTameStartTime, activeMaxTime, rubbingTimer);
                    float kodouPower = Mathf.Lerp(0.05f, 0.15f, dokidokiRate);

                    if (PlayerManager.Instance != null && PlayerManager.Instance.heartBeat != null)
                        PlayerManager.Instance.heartBeat.RequestHeartbeat(kodouPower);
                }

                if (rubbingTimer >= activeMaxTime)
                {
                    rubbingTimer = 0.0f;

                    if (mPlayer.modeRubbing.canMasturbate() && mPlayer.interactTimeout < 0.001f)
                    {
                        if (mPlayer.modeRubbing.shouldMasturbate())
                        {
                            mPlayer.changeCurrentMode(PlayerModes.RUBBING);
                        }
                    }
                }
            }
            else
            {
                rubbingTimer = 0.0f;
            }

        }



	}
}
