using MEC;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    public class StatusMenu : MonoBehaviour
    {
        [Header("Pages (Order: Status, Item, Gear, System)")]
        public MenuPage[] pages;

        [Header("Top Tab Visuals")]
        public Image[] tabBackgrounds;
        public Sprite activeTabSprite;
        public Sprite inactiveTabSprite;

        [Header("Shared Studio Turntable")]
        public GameObject charaStudioRoot;

        [Header("Fade")]
        public CanvasGroup menuGroup;
        public CanvasGroup ingameHudGroup;
        public float fadeDuration = 0.18f;
        float targetAlpha = 0f;
        bool isFading = false;

        bool isClosing = false;

        [Header("Audio")]
        public AudioSource sfx;

        int currentPageIndex = 0;

        public int CurrentPageIndex => currentPageIndex;
        public MenuPage CurrentPage => (pages != null && pages.Length > 0) ? pages[currentPageIndex] : null;

        void OnEnable()
        {
            if (charaStudioRoot != null)
                charaStudioRoot.SetActive(true);

            SelectPage(0, playSound: false);

            if (sfx != null && SystemData.Instance != null && SystemData.Instance.AUDIO_confirmSound != null)
                sfx.PlayOneShot(SystemData.Instance.AUDIO_confirmSound);

            isClosing = false;
            if (menuGroup == null)
                menuGroup = GetComponent<CanvasGroup>();

            if (menuGroup != null)
                menuGroup.alpha = 0f;

            targetAlpha = 1f;
            isFading = true;
        }

        void OnDisable()
        {
            if (CurrentPage != null)
                CurrentPage.OnPageClosed();

            if (charaStudioRoot != null)
                charaStudioRoot.SetActive(false);
        }

        public void OpenMenu()
        {
            if (menuGroup == null)
                menuGroup = GetComponent<CanvasGroup>();

            isClosing = false;
            gameObject.SetActive(true);

            if (menuGroup != null)
                menuGroup.alpha = 0f;

            targetAlpha = 1f;
            isFading = true;
        }

        public void FadeOutAndClose()
        {
            if (!gameObject.activeSelf || isClosing)
                return;

            if (menuGroup == null)
                menuGroup = GetComponent<CanvasGroup>();

            isClosing = true;
            targetAlpha = 0f;
            isFading = true;
        }



        void Update()
        {
            if (isFading && menuGroup != null)
            {
                float dt = Mathf.Min(Time.unscaledDeltaTime, 0.05f);
                float speed = fadeDuration > 0f ? (1f / fadeDuration) : 100f;
                menuGroup.alpha = Mathf.MoveTowards(menuGroup.alpha, targetAlpha, speed * dt);

                if (ingameHudGroup != null)
                    ingameHudGroup.alpha = 1f - menuGroup.alpha;


                if (Mathf.Approximately(menuGroup.alpha, targetAlpha))
                {
                    isFading = false;
                    if (isClosing)
                    {
                        isClosing = false;
                        gameObject.SetActive(false);
                    }
                }
            }

            if (isClosing || pages == null || pages.Length == 0)
                return;

            MenuPage active = CurrentPage;

            // Block tab switching & menu closing while a page has a modal popup open
            if (active != null && active.IsSubWindowOpen)
            {
                if (Input.GetKeyDown(KeyCode.Delete) || Input.GetButtonDown("Cancel") || Input.GetButtonDown("Fire2"))
                    active.HandleCancel();

                return;
            }

            // L1 / R1 Tab Cycling
            if (Input.GetButtonDown("LeftBumper") || Input.GetKeyDown(KeyCode.Q))
            {
                int prev = (currentPageIndex - 1 + pages.Length) % pages.Length;
                SelectPage(prev, playSound: true);
            }
            else if (Input.GetButtonDown("RightBumper") || Input.GetKeyDown(KeyCode.E))
            {
                int next = (currentPageIndex + 1) % pages.Length;
                SelectPage(next, playSound: true);
            }
            // B / Cancel to close Status Menu
            else if (Input.GetKeyDown(KeyCode.Delete) || Input.GetButtonDown("Cancel"))
            {
                CloseMenu();
            }
        }

        public void SelectPage(int index, bool playSound = true)
        {
            if (pages == null || index < 0 || index >= pages.Length)
                return;

            if (CurrentPage != null && CurrentPage.gameObject.activeSelf)
                CurrentPage.OnPageClosed();

            currentPageIndex = index;

            for (int i = 0; i < pages.Length; i++)
            {
                bool isSelected = (i == currentPageIndex);

                if (pages[i] != null)
                    pages[i].gameObject.SetActive(isSelected);

                if (tabBackgrounds != null && i < tabBackgrounds.Length && tabBackgrounds[i] != null)
                {
                    if (activeTabSprite != null && inactiveTabSprite != null)
                        tabBackgrounds[i].sprite = isSelected ? activeTabSprite : inactiveTabSprite;
                }
            }

            if (CurrentPage != null)
                CurrentPage.OnPageOpened();

            if (playSound && sfx != null && SystemData.Instance != null && SystemData.Instance.AUDIO_selectSound != null)
                sfx.PlayOneShot(SystemData.Instance.AUDIO_selectSound);
        }

        public void CloseMenu()
        {
            if (isClosing)
                return;

            if (sfx != null && SystemData.Instance != null && SystemData.Instance.AUDIO_cancelSound != null)
                sfx.PlayOneShot(SystemData.Instance.AUDIO_cancelSound);

            if (GameManager.Instance != null && GameManager.Instance.gamePaused)
                GameManager.Instance.unPauseGame();

            FadeOutAndClose();
        }
    }
}
