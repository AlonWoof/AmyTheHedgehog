using System.Collections;
using System.Collections.Generic;
using UnityEngine;

//////////////////////////////////////
//         2024 AlonWoof            //
//////////////////////////////////////

namespace Amy
{

    public abstract class MenuPage : MonoBehaviour
	{
        // Return true if a sub-dialog (like "Use Item?" or "Confirm Quit?") is open
        // so L1/R1 tab switching pauses and B cancels the sub-dialog first.
        public virtual bool IsSubWindowOpen => false;

        public virtual void OnPageOpened() { }
        public virtual void OnPageClosed() { }

        // Let individual pages override B/Cancel if they have a sub-window open
        public virtual bool HandleCancel() => false;
    }
}
