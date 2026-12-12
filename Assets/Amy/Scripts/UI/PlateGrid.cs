using System;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2026 AlonWoof            //
//////////////////////////////////////

namespace Amy
{
    public class PlateGrid : MonoBehaviour
    {
        [Header("Grid Layout")]
        [Min(1)] public int columns = 3;
        [Min(1)] public int maxVisiblePlates = 9;
        public bool allowSelectEmptySlots = false;
        public bool hideInactivePlates = true;

        [Header("Pool & Cursor")]
        public MenuPlate platePrefab;
        public Transform plateContainer; // Attach a GridLayoutGroup here
        public MenuCursor cursor;

        [Header("Audio")]
        public AudioSource sfx;

        readonly List<MenuPlate> pool = new List<MenuPlate>();

        int activeCount = 0;
        int cursorIndex = 0;

        public int CursorIndex => cursorIndex;
        public IReadOnlyList<MenuPlate> Plates => pool;

        public event Action<int> OnCursorMoved;
        public event Action<int> OnDecide;

        void Awake()
        {
            EnsurePoolSize(maxVisiblePlates);
        }

        public void EnsurePoolSize(int count)
        {
            if (platePrefab == null || plateContainer == null)
                return;

            while (pool.Count < count)
            {
                MenuPlate instance = Instantiate(platePrefab, plateContainer);
                instance.name = $"{platePrefab.name}_{pool.Count}";
                pool.Add(instance);
            }
        }

        /// <summary>
        /// Call from OnPageOpened() after populating the plates.
        /// </summary>
        public void SetActiveCount(int count, bool resetCursor = true)
        {
            EnsurePoolSize(maxVisiblePlates);
            activeCount = Mathf.Clamp(count, 0, pool.Count);

            for (int i = 0; i < pool.Count; i++)
            {
                bool show = hideInactivePlates ? (i < activeCount) : (i < maxVisiblePlates);
                pool[i].gameObject.SetActive(show);
            }

            if (resetCursor)
                cursorIndex = 0;
            else if (activeCount > 0)
                cursorIndex = Mathf.Clamp(cursorIndex, 0, activeCount - 1);

            RefreshCursor(snap: true, notify: true);
        }

        public void HandleNavigationInput(bool inputBlocked = false)
        {
            if (inputBlocked)
                return;

            int selectableCount = allowSelectEmptySlots ? maxVisiblePlates : activeCount;
            if (selectableCount <= 0)
                return;

            Vector2Int dir = ReadDirection();
            if (dir != Vector2Int.zero)
            {
                MoveCursor(dir);
            }

            if (Input.GetKeyDown(KeyCode.E) || Input.GetButtonDown("Action") || Input.GetButtonDown("Submit"))
            {
                OnDecide?.Invoke(cursorIndex);
            }
        }

        Vector2Int ReadDirection()
        {
            bool up = Input.GetKeyDown(KeyCode.W) || Input.GetKeyDown(KeyCode.UpArrow) ||
                      (GameManager.Instance != null && GameManager.Instance.isAnalogDown(AnalogStickDirection.leftStick_Up));

            bool down = Input.GetKeyDown(KeyCode.S) || Input.GetKeyDown(KeyCode.DownArrow) ||
                        (GameManager.Instance != null && GameManager.Instance.isAnalogDown(AnalogStickDirection.leftStick_Down));

            bool left = Input.GetKeyDown(KeyCode.A) || Input.GetKeyDown(KeyCode.LeftArrow) ||
                        (GameManager.Instance != null && GameManager.Instance.isAnalogDown(AnalogStickDirection.leftStick_Left));

            bool right = Input.GetKeyDown(KeyCode.D) || Input.GetKeyDown(KeyCode.RightArrow) ||
                         (GameManager.Instance != null && GameManager.Instance.isAnalogDown(AnalogStickDirection.leftStick_Right));

            if (up) return new Vector2Int(0, -1);
            if (down) return new Vector2Int(0, 1);
            if (left) return new Vector2Int(-1, 0);
            if (right) return new Vector2Int(1, 0);

            return Vector2Int.zero;
        }

        void MoveCursor(Vector2Int dir)
        {
            int selectableCount = allowSelectEmptySlots ? maxVisiblePlates : activeCount;
            if (selectableCount <= 1)
                return;

            int row = cursorIndex / columns;
            int col = cursorIndex % columns;
            int totalRows = Mathf.CeilToInt((float)selectableCount / columns);

            col = (col + dir.x + columns) % columns;
            row = (row + dir.y + totalRows) % totalRows;

            int nextIndex = row * columns + col;

            // Clamp if the last row has fewer items than full column width
            if (nextIndex >= selectableCount)
                nextIndex = selectableCount - 1;

            if (nextIndex != cursorIndex)
            {
                cursorIndex = nextIndex;
                RefreshCursor(snap: false, notify: true);
                PlaySelectSound();
            }
        }

        void RefreshCursor(bool snap, bool notify)
        {
            int selectableCount = allowSelectEmptySlots ? maxVisiblePlates : activeCount;

            if (cursor != null)
            {
                if (selectableCount <= 0)
                    cursor.Hide();
                else if (snap)
                    cursor.SnapTo(pool[cursorIndex].Rect);
                else
                    cursor.MoveTo(pool[cursorIndex].Rect);
            }

            if (notify)
                OnCursorMoved?.Invoke(cursorIndex);
        }

        public void PlaySelectSound()
        {
            if (sfx != null && SystemData.Instance != null && SystemData.Instance.AUDIO_selectSound != null)
                sfx.PlayOneShot(SystemData.Instance.AUDIO_selectSound);
        }

        public void PlayConfirmSound()
        {
            if (sfx != null && SystemData.Instance != null && SystemData.Instance.AUDIO_confirmSound != null)
                sfx.PlayOneShot(SystemData.Instance.AUDIO_confirmSound);
        }

        public void PlayCancelSound()
        {
            if (sfx != null && SystemData.Instance != null && SystemData.Instance.AUDIO_cancelSound != null)
                sfx.PlayOneShot(SystemData.Instance.AUDIO_cancelSound);
        }
    }
}
