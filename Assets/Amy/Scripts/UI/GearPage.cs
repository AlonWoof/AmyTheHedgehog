using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    public class GearPage : MenuPage
    {
        public enum GearEntryKind
        {
            Phone,
            ReturnToNexus,
            Hammer,
            Cloth,
            Slingshot,
            LaceGarter,
            Ukiwa,
            ChaoPlush,
            GlowBracelet
        }

        [System.Serializable]
        public class GearEntry
        {
            public string displayName;
            [TextArea(2, 3)]
            public string description;
            public Sprite icon;
            public GearEntryKind kind;
            [HideInInspector] public bool unlocked = true;
        }

        [Header("Parent Menu & Plate Grid")]
        public StatusMenu statusMenu;
        public PlateGrid plateGrid;

        [Header("Plate Visuals (Optional)")]
        public Sprite normalPlateSprite;
        public Sprite emptyPlateSprite;
        public string actionBadge = "USE";
        public Color availableTint = Color.white;
        public Color dimmedTint = new Color(0.75f, 0.75f, 0.75f, 1f);

        [Header("Entries (Phone, ReturnToNexus, then the 7 UpgradeFlags)")]
        public GearEntry[] entries;

        [Header("Description")]
        public Text descriptionText;
        public string lockedText = "Not unlocked yet.";
        public string cannotWarpText = "Can't warp back to the Nexus right now.";

        readonly List<GearEntry> visibleEntries = new List<GearEntry>();

        void Awake()
        {
            if (plateGrid != null)
            {
                plateGrid.OnCursorMoved += HandleCursorMoved;
                plateGrid.OnDecide += HandleDecide;
            }
        }

        void OnDestroy()
        {
            if (plateGrid != null)
            {
                plateGrid.OnCursorMoved -= HandleCursorMoved;
                plateGrid.OnDecide -= HandleDecide;
            }
        }

        public override void OnPageOpened()
        {
            base.OnPageOpened();

            if (statusMenu == null)
                statusMenu = GetComponentInParent<StatusMenu>();

            RefreshEntries();
        }

        void Update()
        {
            if (plateGrid != null)
                plateGrid.HandleNavigationInput(IsSubWindowOpen);
        }

        public void RefreshEntries()
        {
            visibleEntries.Clear();

            if (plateGrid == null)
                return;

            PlayableCharacter activeCharacter = PlayerManager.Instance != null
                ? PlayerManager.Instance.currentCharacter
                : PlayableCharacter.None;
            UpgradeFlags flags = GetUpgradeFlags();

            if (entries != null)
            {
                for (int i = 0; i < entries.Length; i++)
                {
                    GearEntry entry = entries[i];
                    if (entry == null)
                        continue;

                    if (!IsEntryForCharacter(entry.kind, activeCharacter))
                        continue;

                    entry.unlocked = EvaluateUnlocked(entry.kind, flags);
                    visibleEntries.Add(entry);
                }
            }

            int targetPoolCount = Mathf.Max(plateGrid.maxVisiblePlates, visibleEntries.Count);
            plateGrid.EnsurePoolSize(targetPoolCount);

            IReadOnlyList<MenuPlate> plates = plateGrid.Plates;
            for (int i = 0; i < plates.Count; i++)
            {
                if (i < visibleEntries.Count)
                {
                    GearEntry entry = visibleEntries[i];
                    bool usable = IsEntryUsable(entry);
                    bool isAction = entry.kind == GearEntryKind.Phone || entry.kind == GearEntryKind.ReturnToNexus;

                    Sprite icon = entry.unlocked ? entry.icon : null;
                    string label = entry.unlocked ? entry.displayName : "???";
                    string badge = (isAction && usable) ? actionBadge : null;
                    Color tint = usable ? availableTint : dimmedTint;

                    plates[i].SetData(icon, label, badge, isDimmed: !usable, normalBg: normalPlateSprite, plateTint: tint);
                }
                else
                {
                    plates[i].SetEmpty(emptyPlateSprite);
                }
            }

            plateGrid.SetActiveCount(visibleEntries.Count, resetCursor: true);
        }

        void HandleCursorMoved(int index)
        {
            if (descriptionText == null)
                return;

            if (index < 0 || index >= visibleEntries.Count)
            {
                descriptionText.text = "";
                return;
            }

            GearEntry current = visibleEntries[index];
            if (current == null)
            {
                descriptionText.text = "";
                return;
            }

            if (!current.unlocked)
                descriptionText.text = lockedText;
            else if (current.kind == GearEntryKind.ReturnToNexus && !CanReturnToNexus())
                descriptionText.text = cannotWarpText;
            else
                descriptionText.text = current.description;
        }

        void HandleDecide(int index)
        {
            if (index < 0 || index >= visibleEntries.Count)
            {
                if (plateGrid != null)
                    plateGrid.PlayCancelSound();
                return;
            }

            GearEntry current = visibleEntries[index];
            if (current == null || !current.unlocked)
            {
                if (plateGrid != null)
                    plateGrid.PlayCancelSound();
                return;
            }

            switch (current.kind)
            {
                case GearEntryKind.ReturnToNexus:
                    if (!CanReturnToNexus())
                    {
                        if (plateGrid != null)
                            plateGrid.PlayCancelSound();
                        return;
                    }

                    if (plateGrid != null)
                        plateGrid.PlayConfirmSound();

                    CloseAndUnpause();
                    PlayerManager.Instance.getPlayer().startWarp("WarpCenter", 7);
                    break;

                case GearEntryKind.Phone:
                    if (plateGrid != null)
                        plateGrid.PlayConfirmSound();

                    CloseAndUnpause();
                    TriggerPhonePlaceholder();
                    break;

                default:
                    // Passive upgrade entries only display their description.
                    if (plateGrid != null)
                        plateGrid.PlayCancelSound();
                    break;
            }
        }

        bool IsEntryForCharacter(GearEntryKind kind, PlayableCharacter character)
        {
            switch (kind)
            {
                case GearEntryKind.Phone:
                case GearEntryKind.ReturnToNexus:
                    return true;

                case GearEntryKind.Hammer:
                case GearEntryKind.Cloth:
                case GearEntryKind.Slingshot:
                case GearEntryKind.LaceGarter:
                    return character == PlayableCharacter.Amy;

                case GearEntryKind.Ukiwa:
                case GearEntryKind.ChaoPlush:
                case GearEntryKind.GlowBracelet:
                    return character == PlayableCharacter.Cream;

                default:
                    return false;
            }
        }

        bool EvaluateUnlocked(GearEntryKind kind, UpgradeFlags flags)
        {
            if (kind == GearEntryKind.Phone || kind == GearEntryKind.ReturnToNexus)
                return true;

            if (flags == null)
                return false;

            switch (kind)
            {
                case GearEntryKind.Hammer: return flags.hasHammer;
                case GearEntryKind.Cloth: return flags.hasCloth;
                case GearEntryKind.Slingshot: return flags.hasSlingshot;
                case GearEntryKind.LaceGarter: return flags.hasLaceGarter;
                case GearEntryKind.Ukiwa: return flags.hasUkiwa;
                case GearEntryKind.ChaoPlush: return flags.hasChaoPlush;
                case GearEntryKind.GlowBracelet: return flags.hasGlowBracelet;
                default: return false;
            }
        }

        UpgradeFlags GetUpgradeFlags()
        {
            if (PlayerManager.Instance == null)
                return null;

            return PlayerManager.Instance.upgradeFlags;
        }

        void CloseAndUnpause()
        {
            if (statusMenu != null)
                statusMenu.CloseMenu();
            else if (GameManager.Instance != null && GameManager.Instance.gamePaused)
                GameManager.Instance.unPauseGame();
        }

        bool CanReturnToNexus()
        {
            if (PlayerManager.Instance == null || PlayerManager.Instance.isPrologue())
                return false;

            Player player = PlayerManager.Instance.getPlayer();
            return player != null && player.canWarp();
        }

        void TriggerPhonePlaceholder()
        {
            if (PlayerManager.Instance == null)
                return;

            if (PlayerManager.Instance.currentCharacter == PlayableCharacter.Amy)
                PlayerManager.Instance.characterSwitch(PlayableCharacter.Cream);
            else
                PlayerManager.Instance.characterSwitch(PlayableCharacter.Amy);
        }

        bool IsEntryUsable(GearEntry entry)
        {
            if (!entry.unlocked)
                return false;

            if (entry.kind == GearEntryKind.ReturnToNexus)
                return CanReturnToNexus();

            return true;
        }
    }
}
