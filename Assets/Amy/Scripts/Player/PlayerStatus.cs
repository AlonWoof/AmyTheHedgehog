using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

    [System.Serializable]
    public class PlayerStatus
    {
        public const float MAX_COMFORT = 100.0f;
        public const float COMFORT_HIGH = 75.0f; // Happy idles, radio dance, peppy movement
        public const float COMFORT_LOW = 34.0f; // Heavy movement, twilight vignette starts
        public const float COMFORT_CRIT = 15.0f; // HUD danger pulse, "No more please..."

        public bool isHighComfort => currentComfort >= COMFORT_HIGH;
        public bool isLowComfort => currentComfort <= COMFORT_LOW;
        public bool isCritComfort => currentComfort <= COMFORT_CRIT;

        public float currentComfort = 100.0f;

        public float maxMagic = 25.0f;
        public float currentMagic = 25.0f;

        public float speedBonus = 0.0f;

        public float jumpTimeBonus = 0.0f;
        public float jumpPowerBonus = 0.0f;

        public float lungCapacity = 20.0f;
        public float dirtiness = 0.0f;

        public float baseMeleeDamage = 10.0f;
        public float baseRangedDamage = 5.0f;

        public PlayerStatusFX statusFX;
        public int currentVibes;
        public int seenByCount;

        public PlayerNPCLocation npcLocation = PlayerNPCLocation.None;

        public List<ItemData> items;

        public PlayerStatus makeCopy()
        {
            PlayerStatus ns = new PlayerStatus();

            ns.currentComfort = currentComfort;

            ns.speedBonus = speedBonus;


            ns.lungCapacity = lungCapacity;
            ns.dirtiness = dirtiness;


            ns.statusFX = statusFX;
            ns.currentVibes = currentVibes;
            ns.seenByCount = 0;

            ns.items = new List<ItemData>();

            foreach (ItemData i in items)
            {
                ns.items.Add(ItemData.getItemData(i.getHash()));
            }

            return ns;
        }

        public void clampValues()
        {
            //if (currentMood != currentMood)
            //    currentMood = 0;

            if (currentComfort != currentComfort)
                currentComfort = 0;

            if (currentMagic != currentMagic)
                currentMagic = 0;

            currentComfort = Mathf.Clamp(currentComfort, 0, getMaxComfort());
            currentMagic = Mathf.Clamp(currentMagic, 0, maxMagic);
            dirtiness = Mathf.Clamp01(dirtiness);
        }

        public bool addItem(string itemName)
        {
            return addItem(Animator.StringToHash(itemName.ToLower()));
        }

        public bool addItem(int itemHash)
        {
            ItemData i = ItemData.getItemData(itemHash);

            if (i == null)
                return false;

            if (items.Count >= 10)
            {
                return false;
            }

            items.Add(i);
            return true;
        }

        public bool checkStatusEffect(PlayerStatusFX fx)
        {
            return (statusFX & fx) == fx;
        }

        public bool checkStatusEffect(int fx)
        {
            return ((int)statusFX & fx) == fx;
        }

        public void setStatusEffect(PlayerStatusFX fx)
        {
            statusFX |= fx;
        }

        public void unSetStatusEffect(PlayerStatusFX fx)
        {
            statusFX &= ~fx;
        }

        public void clearStatusEffects()
        {
            statusFX = PlayerStatusFX.None;
        }

        public bool checkVibe(VibeType v)
        {
            return ((currentVibes & (int)v) == (int)v);
        }

        public bool checkVibe(int v)
        {
            return ((currentVibes & v) == v);
        }

        public void setVibe(VibeType v)
        {
            currentVibes |= (int)v;
        }

        public void unSetVibe(VibeType v)
        {
            currentVibes &= ~(int)v;
        }

        public void advanceDayStatus()
        {
            //Mostly removes buffs. 
            unSetStatusEffect(PlayerStatusFX.Scared);
            unSetStatusEffect(PlayerStatusFX.BlueDay);
            unSetStatusEffect(PlayerStatusFX.GoodFood);
            unSetStatusEffect(PlayerStatusFX.Tired);
            unSetStatusEffect(PlayerStatusFX.RecentOrgasm);
            unSetStatusEffect(PlayerStatusFX.Embarrassed);

            //Heal
            currentComfort = getMaxComfort();
            currentMagic = maxMagic;
        }

        public float getMaxComfort()
        {
            float baseComfort = MAX_COMFORT;

            // Lingering physical/ambient soft caps
            if (checkStatusEffect(PlayerStatusFX.Tired)) baseComfort -= 30.0f;
            if (checkStatusEffect(PlayerStatusFX.Dirty)) baseComfort -= 25.0f;
            if (checkStatusEffect(PlayerStatusFX.BlueDay)) baseComfort -= 15.0f;
            if (checkStatusEffect(PlayerStatusFX.Embarrassed)) baseComfort -= 5.0f * seenByCount;
            if (checkStatusEffect(PlayerStatusFX.Horny)) baseComfort -= 5.0f;

            // Relaxed offsets up to 15% of active caps (e.g. a warm bath soothes BlueDay!)
            if (checkStatusEffect(PlayerStatusFX.Relaxed)) baseComfort += 15.0f;

            // Never caps below 20% so soft caps never cause unfair knockouts
            return Mathf.Clamp(baseComfort, 20.0f, MAX_COMFORT);
        }

        public float getDistressWeight()
        {
            // Completely clear screen when Comfort is 75% or higher
            float comfortDistress = Mathf.InverseLerp(COMFORT_HIGH, 0.0f, currentComfort) * 0.85f;

            if (checkStatusEffect(PlayerStatusFX.Scared))
                comfortDistress = Mathf.Max(comfortDistress, 0.80f);

            return Mathf.Clamp01(comfortDistress);
        }


        public void determineNPCLocation()
        {
            int r = Random.Range((int)PlayerNPCLocation.WatchTV, (int)PlayerNPCLocation.MAX);
            npcLocation = (PlayerNPCLocation)r;
        }
    }
}
