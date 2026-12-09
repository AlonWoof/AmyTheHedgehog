using MEC;
using System.Collections;
using System.Collections.Generic;
using System.Reflection;
using UnityEngine;
using UnityEngine.SocialPlatforms.Impl;
using UnityEngine.UI;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

    public enum DebugInfoPage
    {
        None,
        PlayerInstance,
        AmyStatus,
        CreamStatus,
        InventoryInfo,
        SceneInfo,
        EventInfo,
        StoryFlags,
        AIInfo,
        PageCount
    }
    public class HUD_DebugInfo : MonoBehaviour
	{
		public Text dbg_text;
		public Player player;
		public AIPlayer aiplayer;


		public int countedTriangles = 0;
		public int maxTriangles = 0;

		public CoroutineHandle countTriangleCoroutine;
		public int maxAllowedTriangles = 100000;
		public bool tooManyTris = false;

		public DebugInfoPage currentPage;
        private int statusCursorIndex = 0;
        private int upgradeCursorIndex = 0;
        private float prevDpadY = 0f;
        private float prevDpadX = 0f;

        private FieldInfo[] getUpgradeFlagFields()
        {
            List<FieldInfo> boolFields = new List<FieldInfo>();

            foreach (FieldInfo field in typeof(UpgradeFlags).GetFields(BindingFlags.Public | BindingFlags.Instance))
            {
                if (field.FieldType == typeof(bool))
                    boolFields.Add(field);
            }

            return boolFields.ToArray();
        }


        private string getStoryFlagLabel(int hash)
        {
            foreach (string name in PlayerManager.defaultStoryFlags)
            {
                if (Animator.StringToHash(name) == hash)
                    return name;
            }

            return "Hash (" + hash + ")";
        }


        // Start is called before the first frame update
        void Start()
	    {
	        
	    }



		// Update is called once per frame
		void Update()
	    {

			if (!GameManager.Instance.debugMode)
				return;

			if(Input.GetKeyDown(KeyCode.F3))
            {
				currentPage++;

				if (currentPage == DebugInfoPage.PageCount)
					currentPage = DebugInfoPage.None;
            }

			handleStatusMenuInput();
			handleStoryFlagsMenuInput();
        }

        void handleStatusMenuInput()
        {
            if (currentPage != DebugInfoPage.AmyStatus && currentPage != DebugInfoPage.CreamStatus)
                return;

            // Replace "DPad Y" / "DPad X" with whatever you named axes 6 & 7 in Input Manager
            float dpadY = Input.GetAxisRaw("Dpad Y");
            float dpadX = Input.GetAxisRaw("Dpad X");

            // Edge-trigger so holding the D-pad only moves 1 step per press
            bool upPressed = (dpadY > 0.5f && prevDpadY <= 0.5f) || Input.GetKeyDown(KeyCode.UpArrow);
            bool downPressed = (dpadY < -0.5f && prevDpadY >= -0.5f) || Input.GetKeyDown(KeyCode.DownArrow);
            bool togglePressed = (Mathf.Abs(dpadX) > 0.5f && Mathf.Abs(prevDpadX) <= 0.5f)
                                 || Input.GetKeyDown(KeyCode.RightArrow)
                                 || Input.GetKeyDown(KeyCode.LeftArrow)
                                 || Input.GetKeyDown(KeyCode.Return);

            prevDpadY = dpadY;
            prevDpadX = dpadX;

            // Build list of toggleable flags (skipping None)
            List<PlayerStatusFX> flags = new List<PlayerStatusFX>();
            foreach (PlayerStatusFX fx in System.Enum.GetValues(typeof(PlayerStatusFX)))
            {
                if (fx != PlayerStatusFX.None)
                    flags.Add(fx);
            }

            int totalRows = flags.Count + 1;

            if (upPressed)
                statusCursorIndex = (statusCursorIndex - 1 + totalRows) % totalRows;

            if (downPressed)
                statusCursorIndex = (statusCursorIndex + 1) % totalRows;

            if (togglePressed)
            {
                PlayableCharacter targetChara = (currentPage == DebugInfoPage.AmyStatus)
                    ? PlayableCharacter.Amy
                    : PlayableCharacter.Cream;

                PlayerStatus pstats = PlayerManager.Instance.getCharacterStatus(targetChara);

                if (statusCursorIndex < flags.Count)
                    pstats.statusFX ^= flags[statusCursorIndex];
                else
                    pstats.clearStatusEffects();

                pstats.clampValues();

                if (PlayerManager.Instance.currentCharacter == targetChara && player != null)
                {
                    player.updateExpression();
                    player.updateHealth();
                }
            }
        }

        void handleStoryFlagsMenuInput()
        {
            if (currentPage != DebugInfoPage.StoryFlags)
                return;

            float dpadY = Input.GetAxisRaw("Dpad Y");
            float dpadX = Input.GetAxisRaw("Dpad X");

            bool upPressed = (dpadY > 0.5f && prevDpadY <= 0.5f) || Input.GetKeyDown(KeyCode.UpArrow);
            bool downPressed = (dpadY < -0.5f && prevDpadY >= -0.5f) || Input.GetKeyDown(KeyCode.DownArrow);
            bool togglePressed = (Mathf.Abs(dpadX) > 0.5f && Mathf.Abs(prevDpadX) <= 0.5f)
                                 || Input.GetKeyDown(KeyCode.RightArrow)
                                 || Input.GetKeyDown(KeyCode.LeftArrow)
                                 || Input.GetKeyDown(KeyCode.Return);

            prevDpadY = dpadY;
            prevDpadX = dpadX;

            FieldInfo[] upgradeFields = getUpgradeFlagFields();
            List<StoryFlag> sFlags = PlayerManager.Instance.storyFlags;

            int totalRows = upgradeFields.Length + sFlags.Count;
            if (totalRows == 0)
                return;

            upgradeCursorIndex = Mathf.Clamp(upgradeCursorIndex, 0, totalRows - 1);

            if (upPressed)
                upgradeCursorIndex = (upgradeCursorIndex - 1 + totalRows) % totalRows;

            if (downPressed)
                upgradeCursorIndex = (upgradeCursorIndex + 1) % totalRows;

            if (togglePressed)
            {
                if (upgradeCursorIndex < upgradeFields.Length)
                {
                    if (PlayerManager.Instance.upgradeFlags == null)
                        PlayerManager.Instance.upgradeFlags = new UpgradeFlags();

                    FieldInfo field = upgradeFields[upgradeCursorIndex];
                    bool val = (bool)field.GetValue(PlayerManager.Instance.upgradeFlags);
                    field.SetValue(PlayerManager.Instance.upgradeFlags, !val);
                }
                else
                {
                    int storyIdx = upgradeCursorIndex - upgradeFields.Length;
                    sFlags[storyIdx].isFinished = !sFlags[storyIdx].isFinished;
                }
            }
        }

        private void LateUpdate()
        {
			setText();

		}

		void setText()
		{


			if (!player)
			{
				player = PlayerManager.Instance.getPlayer();
				dbg_text.text = "";
				return;
			}

			if (currentPage == DebugInfoPage.None)
			{
				dbg_text.text = "";
				return;
			}

			PlayerStatus pstats = player.getStatus();

			string dbgstr = "DEBUG INFO " + (int)currentPage + "/" + ((int)DebugInfoPage.PageCount-1) + "\n\n";

			switch(currentPage)
            {
				case DebugInfoPage.PlayerInstance:
					dbgstr += getPlayerInstanceInfo();
					break;

				case DebugInfoPage.AmyStatus:
					dbgstr += getPlayerStatus(PlayableCharacter.Amy);
					break;

				case DebugInfoPage.CreamStatus:
					dbgstr += getPlayerStatus(PlayableCharacter.Cream);
					break;

				case DebugInfoPage.InventoryInfo:
					dbgstr += getInventoryInfo();
					break;

				case DebugInfoPage.EventInfo:
					dbgstr += getEventInfo();
					break;

                case DebugInfoPage.StoryFlags:
                    dbgstr += getStoryFlagsInfo();
                    break;

                case DebugInfoPage.SceneInfo:
					dbgstr += getSceneInfo();
					break;

				case DebugInfoPage.AIInfo:
					dbgstr += getAIInfo();
					break;
			}

			dbg_text.text = dbgstr;
		}

		string getPlayerStatus(PlayableCharacter mChara)
        {
			PlayerStatus pstats = PlayerManager.Instance.getCharacterStatus(mChara);

			string dbgstr = "";

			switch(mChara)
            {
				case PlayableCharacter.Amy:
					dbgstr += "<color=#F6A3BBFF>AMY ";
					break;
				case PlayableCharacter.Cream:
					dbgstr += "<color=#F8E0B8FF>CREAM ";
					break;
			}

			dbgstr += "STATUS</color>\n";

			if (PlayerManager.Instance.currentCharacter != mChara)
				dbgstr += "\n(Currently Resting)\n\n";
			else
				dbgstr += "\n\n\n";

			dbgstr += "Comfort: " + pstats.currentComfort + " / " + PlayerStatus.MAX_COMFORT + "\n";
            dbgstr += "Despair: " + (PlayerStatus.MAX_COMFORT - pstats.getMaxComfort()) + "\n";
            dbgstr += "Magic: " + pstats.currentMagic + " / " + pstats.maxMagic + "\n";
			dbgstr += "seenByCount: " + pstats.seenByCount + "\n";

            dbgstr += "\nStatus Effects (Up/Down + Action):\n";
            int rowIndex = 0;

            foreach (PlayerStatusFX fx in System.Enum.GetValues(typeof(PlayerStatusFX)))
            {
                if (fx == PlayerStatusFX.None)
                    continue;

                bool isSelected = (rowIndex == statusCursorIndex);
                bool isActive = pstats.checkStatusEffect(fx);

                string prefix = isSelected ? "<color=#FFFF00FF>> " : "  ";
                string state = isActive ? "[ON]  " : "[OFF] ";
                string suffix = isSelected ? "</color>\n" : "\n";

                dbgstr += prefix + state + fx.ToString() + suffix;
                rowIndex++;
            }

            dbgstr += "\n\nVibes: ";

			if(pstats.checkVibe(VibeType.Safe))
				dbgstr += "Safe ";

			if (pstats.checkVibe(VibeType.Pretty))
				dbgstr += "Pretty ";

			if (pstats.checkVibe(VibeType.Fun))
				dbgstr += "Fun ";

			if (pstats.checkVibe(VibeType.Dark))
				dbgstr += "Dark ";

			if (pstats.checkVibe(VibeType.Scary))
				dbgstr += "Scary ";

			if (pstats.checkVibe(VibeType.Dirty))
				dbgstr += "Dirty ";


			dbgstr += "\nDirtyness: " + pstats.dirtiness;


			return dbgstr;
		}



		string getPlayerInstanceInfo()
        {

			player = PlayerManager.Instance.getPlayer();
			PlayerStatus pstats = player.getStatus();

			string dbgstr = "";

			dbgstr += "Mode: " + player.dbg_getModeString() + "\n";
			dbgstr += "Accel \n X: " + player.acceleration.x +
				"\n Y: " + player.acceleration.y +
				"\n Z: " + player.acceleration.z + "\n\n";

			dbgstr += "Dir \n X: " + player.direction.x +
				"\n Y: " + player.direction.y +
				"\n Z: " + player.direction.z + "\n\n";

			dbgstr += "Speed \n X: " + player.speed.x +
				"\n Y: " + player.speed.y +
				"\n Z: " + player.speed.z + "\n\n";

			dbgstr += "Idle Timer: " + player.modeBasic.idleCounter + "\n\n";


			dbgstr += "isOnGround: " + player.isOnGround + "\n";
			dbgstr += "isSliding: " + player.isSliding + "\n";
			dbgstr += "isAttacking: " + player.isAttacking + "\n";
			dbgstr += "isHammerJumping: " + player.isAttacking + "\n";
			dbgstr += "mutekiTimer: " + player.mutekiTimer + "\n";
			dbgstr += "attackTimer: " + player.attackTimer + "\n";
			dbgstr += "framesAirborne: " + player.framesAirborne + "\n";
			dbgstr += "framesGrounded: " + player.framesGrounded + "\n";
			dbgstr += "hammerJumpCharge: " + player.hammerJumpCharge + "\n";
			dbgstr += "canAirAttack: " + player.canAirAttack + "\n";
			dbgstr += "waterDepth: " + player.getWaterDepth() + "\n";


			return dbgstr;
		}

		string getInventoryInfo()
        {
			player = PlayerManager.Instance.getPlayer();
			PlayerStatus pstats = player.getStatus();

			string dbgstr = "INVENTORY: \n\n";

			foreach(ItemData i in pstats.items)
            {
				dbgstr += "   " + i.name + "\n";

            }

			return dbgstr;
		}

		string getEventInfo()
		{
			string dbgstr = "";

			dbgstr += "EVENT INFO: \n";

			dbgstr += "\n";

			for(int i = 0; i < 5; i++)
            {
				dbgstr += "\ndailyNumber" + i + ": " + PlayerManager.Instance.todayEvents.dayNumbers[i];
            }

			dbgstr += "\n\nuniverseNumber: " + PlayerManager.Instance.universeNumber;

			if (PlayerManager.Instance.currentCharacter != PlayableCharacter.Amy)
				dbgstr += "\n\nAmy Location: " + PlayerManager.getPlayerNPCLocationString(PlayerManager.Instance.AmyStatus.npcLocation);

			if (PlayerManager.Instance.currentCharacter != PlayableCharacter.Cream)
				dbgstr += "\n\nCream Location: " + PlayerManager.getPlayerNPCLocationString(PlayerManager.Instance.CreamStatus.npcLocation);

			return dbgstr;
		}

        string getStoryFlagsInfo()
        {
            if (PlayerManager.Instance.upgradeFlags == null)
                PlayerManager.Instance.upgradeFlags = new UpgradeFlags();

            UpgradeFlags uFlags = PlayerManager.Instance.upgradeFlags;
            FieldInfo[] upgradeFields = getUpgradeFlagFields();
            List<StoryFlag> sFlags = PlayerManager.Instance.storyFlags;

            string dbgstr = "UPGRADE FLAGS (Up/Down + Action):\n";
            int row = 0;

            for (int i = 0; i < upgradeFields.Length; i++)
            {
                bool isSelected = (row == upgradeCursorIndex);
                bool isActive = (bool)upgradeFields[i].GetValue(uFlags);

                string prefix = isSelected ? "<color=#FFFF00FF>> " : "  ";
                string state = isActive ? "[ON]  " : "[OFF] ";
                string suffix = isSelected ? "</color>\n" : "\n";

                dbgstr += prefix + state + upgradeFields[i].Name + suffix;
                row++;
            }

            dbgstr += "\nSTORY FLAGS:\n";

            if (sFlags.Count == 0)
            {
                dbgstr += "  SORRY NOTHING\n";
            }
            else
            {
                for (int i = 0; i < sFlags.Count; i++)
                {
                    bool isSelected = (row == upgradeCursorIndex);
                    bool isActive = sFlags[i].isFinished;

                    string prefix = isSelected ? "<color=#FFFF00FF>> " : "  ";
                    string state = isActive ? "[ON]  " : "[OFF] ";
                    string suffix = isSelected ? "</color>\n" : "\n";

                    dbgstr += prefix + state + getStoryFlagLabel(sFlags[i].sceneHash) + suffix;
                    row++;
                }
            }

            return dbgstr;
        }

        string getSceneInfo()
        {

			if (!countTriangleCoroutine.IsRunning)
				countTriangleCoroutine = Timing.RunCoroutine(countTriangles(), Segment.RealtimeUpdate, gameObject);

			string dbgstr = "";

			dbgstr += "SCENE INFO: \n";

			dbgstr += "\nTriangle Budget: ";

			if (tooManyTris)
				dbgstr += "<color=#FF0000FF>";

			dbgstr += countedTriangles;

			if (tooManyTris)
			{
				dbgstr += "</color>";

				//artificial lag to hammer the point home
				countTriangles();
			}


			dbgstr += " / " + maxAllowedTriangles;

			dbgstr += "\nMax Triangle: " + maxTriangles;

			return dbgstr;
		}


		IEnumerator<float> countTriangles()
        {
			int tris = 0;

			float dst = GameManager.Instance.mainCamera.farClipPlane;

			int iter = 0;

			foreach (MeshFilter r in FindObjectsOfType<MeshFilter>())
			{
				//if(Vector3.Distance(GameManager.Instance.mainCamera.transform.position, r.transform.position) < dst)

				if (r.gameObject.GetComponent<Renderer>())
				{
					if (r.gameObject.GetComponent<Renderer>().isVisible)
						tris += (r.sharedMesh.triangles.Length / 3);
				}

				iter++;

				if (iter > 30)
				{
					iter = 0;
					yield return 0f;
				}
			}

			countedTriangles = tris;

			if (countedTriangles > maxAllowedTriangles)
			{
				//Application.targetFrameRate = 31;
				tooManyTris = true;
			}
			else
			{
				//Application.targetFrameRate = 61;
				tooManyTris = false;
			}

			if (countedTriangles > maxTriangles)
				maxTriangles = countedTriangles;
		}


		string getAIInfo()
		{
			string dbgstr = "";

			dbgstr += "AI INFO: \n";

			if (!aiplayer)
				aiplayer = FindObjectOfType<AIPlayer>();

			if (!aiplayer)
			{
				if ((Time.frameCount & 32) > 0)
					return dbgstr + "\n\n NO AI PLAYER DETECTED";
				else
					return dbgstr;
			}

			dbgstr += "\nVirtualAnalogX: " + aiplayer.virtualAnalogX;
			dbgstr += "\nVirtualAnalogY: " + aiplayer.virtualAnalogY;

			dbgstr += "\nVirtualJumpDown: " + aiplayer.virtualJumpDown;
			dbgstr += "\nVirtualJumpHeld: " + aiplayer.virtualJumpHeld;

			dbgstr += "\nJumpTimer: " + aiplayer.jumpTimer;

			return dbgstr;
		}
	}
}
