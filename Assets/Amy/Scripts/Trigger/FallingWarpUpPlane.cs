using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

	public class FallingWarpUpPlane : MonoBehaviour
	{
        public float warpYPos = 0.0f;
        public bool warpToSafePoint = false;

        private void OnTriggerEnter(Collider other)
        {
            Player pl = other.GetComponentInChildren<Player>();

            if (pl)
            {
                Vector3 pos = pl.transform.position;
                pos.y = warpYPos;

                pl.transform.position = pos;

                if(warpToSafePoint)
                {
                    pl.transform.position = pl.lastSafeGroundPosition;
                    pl.changeCurrentMode(PlayerModes.NORMAL);
                    pl.clearAccel();
                    pl.clearSpeed();
                }
            }
        }
    }
}
