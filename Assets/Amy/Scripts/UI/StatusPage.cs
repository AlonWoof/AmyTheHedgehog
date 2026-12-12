using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    [Serializable]
    public class FeelingUIData
    {
        public PlayerStatusFX flag;
        public string displayName;
        public bool isPositive;
        public Sprite icon;

        [TextArea(2, 4)]
        public string description;

        [TextArea(2, 4)]
        public string creamDescription;

        public string GetDescription(bool isCream)
        {
            if (isCream && !string.IsNullOrEmpty(creamDescription))
                return creamDescription;

            return description;
        }
    }



    public class StatusPage : MenuPage
    {
        [Header("Gauges & Parameter Numbers")]
        public Image comfortFill;
        public Text comfortValueText; // e.g. "100 / 100"

        public Image magicFill;
        public Text magicValueText;   // e.g. "50 / 50"

        [Header("Feelings (3x3 PlateGrid)")]
        public PlateGrid feelingsGrid;
        public Sprite emptyPlateSprite;
        public Sprite normalPlateSprite;

        [Header("Feeling Definitions (Set in Inspector)")]
        public List<FeelingUIData> feelingCatalog = new List<FeelingUIData>();

        [Header("Feeling Plate Tints")]
        public Color positiveTint = new Color(0.76f, 0.96f, 0.84f); // Soft mint
        public Color negativeTint = new Color(0.96f, 0.74f, 0.80f); // Soft rose

        [Header("Bottom Help Window")]
        public HelpWindow helpWindow;
        public Sprite defaultHelpIcon;
        public string noFeelingsTitle = "Calm & Steady";
        [TextArea(2, 3)]
        public string noFeelingsBody = "No special feelings right now. Everything feels peaceful!";

        readonly List<FeelingUIData> activeFeelings = new List<FeelingUIData>();

        void Awake()
        {
            if (feelingsGrid != null)
            {
                feelingsGrid.columns = 3;
                feelingsGrid.maxVisiblePlates = 9;
                feelingsGrid.allowSelectEmptySlots = false;
                feelingsGrid.OnCursorMoved += HandleCursorMoved;
            }
        }

        void OnDestroy()
        {
            if (feelingsGrid != null)
                feelingsGrid.OnCursorMoved -= HandleCursorMoved;
        }

        public override void OnPageOpened()
        {
            RefreshParameters();
            RefreshFeelings();
        }

        void Update()
        {
            if (feelingsGrid != null)
                feelingsGrid.HandleNavigationInput();
        }

        void RefreshParameters()
        {
            if (PlayerManager.Instance == null)
                return;

            PlayerStatus status = PlayerManager.Instance.getCurrentPlayerStatus();
            if (status == null)
                return;

            float curComfort = status.currentComfort;
            float maxComfort = Mathf.Max(1f, PlayerStatus.MAX_COMFORT);

            if (comfortFill != null)
                comfortFill.fillAmount = Mathf.Clamp01(curComfort / maxComfort);

            if (comfortValueText != null)
                comfortValueText.text = $"{Mathf.CeilToInt(curComfort)} / {Mathf.CeilToInt(maxComfort)}";

            float curMagic = status.currentMagic;
            float maxMagic = Mathf.Max(1f, status.maxMagic);

            if (magicFill != null)
                magicFill.fillAmount = Mathf.Clamp01(curMagic / maxMagic);

            if (magicValueText != null)
                magicValueText.text = $"{Mathf.CeilToInt(curMagic)} / {Mathf.CeilToInt(maxMagic)}";
        }

        void RefreshFeelings()
        {
            activeFeelings.Clear();

            PlayerStatusFX currentFX = PlayerStatusFX.None;
            if (PlayerManager.Instance != null && PlayerManager.Instance.getCurrentPlayerStatus() != null)
            {
                currentFX = PlayerManager.Instance.getCurrentPlayerStatus().statusFX;
            }

            // Collect every active bitflag that has an entry in feelingCatalog
            for (int i = 0; i < feelingCatalog.Count; i++)
            {
                FeelingUIData entry = feelingCatalog[i];
                if (entry == null || entry.flag == PlayerStatusFX.None)
                    continue;

                if ((currentFX & entry.flag) != 0)
                    activeFeelings.Add(entry);
            }

            if (feelingsGrid == null)
                return;

            feelingsGrid.EnsurePoolSize(9);

            for (int i = 0; i < 9; i++)
            {
                MenuPlate plate = feelingsGrid.Plates[i];
                if (i < activeFeelings.Count)
                {
                    FeelingUIData data = activeFeelings[i];
                    Color tint = data.isPositive ? positiveTint : negativeTint;
                    plate.SetData(data.icon, data.displayName, badge: null, isDimmed: false, normalBg: normalPlateSprite, plateTint: tint);
                }
                else
                {
                    plate.SetEmpty(emptyPlateSprite);
                }
            }

            // Automatically snaps MenuCursor to plate 0 (or hides it if 0 active feelings)
            feelingsGrid.SetActiveCount(activeFeelings.Count, resetCursor: true);
        }

        void HandleCursorMoved(int index)
        {
            if (helpWindow == null)
                return;

            if (activeFeelings.Count == 0 || index < 0 || index >= activeFeelings.Count)
            {
                helpWindow.SetHelp(defaultHelpIcon, noFeelingsTitle, noFeelingsBody);
                return;
            }

            bool isCream = PlayerManager.Instance != null &&
                           PlayerManager.Instance.currentCharacter == PlayableCharacter.Cream;

            FeelingUIData selected = activeFeelings[index];
            helpWindow.SetHelp(selected.icon, selected.displayName, selected.GetDescription(isCream));
        }

    }
}
