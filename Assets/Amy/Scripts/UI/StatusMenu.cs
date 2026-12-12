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
        public float fadeDuration = 0.18f;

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
            isClosing = false;
            gameObject.SetActive(true);

            if (menuGroup != null)
                menuGroup.alpha = 0f;

            Timing.KillCoroutines(gameObject);
            Timing.RunCoroutine(fadeRoutine(1f, deactivateAtEnd: false), Segment.RealtimeUpdate, gameObject);
        }

        public void FadeOutAndClose()
        {
            if (!gameObject.activeSelf || isClosing)
                return;

            isClosing = true;
            Timing.KillCoroutines(gameObject);
            Timing.RunCoroutine(fadeRoutine(0f, deactivateAtEnd: true), Segment.RealtimeUpdate, gameObject);
        }

        IEnumerator<float> fadeRoutine(float targetAlpha, bool deactivateAtEnd)
        {
            float start = menuGroup != null ? menuGroup.alpha : 1f;
            float elapsed = 0f;

            while (elapsed < fadeDuration)
            {
                elapsed += Time.unscaledDeltaTime;
                if (menuGroup != null)
                    menuGroup.alpha = Mathf.Lerp(start, targetAlpha, Mathf.Clamp01(elapsed / fadeDuration));

                yield return 0f;
            }

            if (menuGroup != null)
                menuGroup.alpha = targetAlpha;

            if (deactivateAtEnd)
            {
                isClosing = false;
                gameObject.SetActive(false);
            }
        }

        void Update()
        {
            if (pages == null || pages.Length == 0)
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
            else if (Input.GetKeyDown(KeyCode.Delete) || Input.GetButtonDown("Cancel") || Input.GetButtonDown("Fire2"))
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
            if (sfx != null && SystemData.Instance != null && SystemData.Instance.AUDIO_cancelSound != null)
                sfx.PlayOneShot(SystemData.Instance.AUDIO_cancelSound);

            gameObject.SetActive(false);

            if (GameManager.Instance != null && GameManager.Instance.gamePaused)
                GameManager.Instance.unPauseGame();
        }
    }
}
