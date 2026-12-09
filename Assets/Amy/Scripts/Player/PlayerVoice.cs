using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using MEC;

/* Copyright 2021 Jennifer Haden */
namespace Amy
{

	public class PlayerVoice : MonoBehaviour
	{

        public AudioClip[] basicAttack;
        public AudioClip[] powerAttack;

        public AudioClip[] smallPain;
        public AudioClip[] largePain;

        public AudioClip[] falling;
        public AudioClip[] die;
        public AudioClip[] drown;

        public AudioClip[] jumping;
        public AudioClip[] altJumping;

        public AudioClip[] groundAttack;
        public AudioClip[] airAttack;

        public AudioClip[] scared;
        public AudioClip[] breath;

        public AudioClip[] rubbing;
        public AudioClip[] cumming;
        public AudioClip[] kya;

        public AudioSource voiceSource;

        public float pitchMin = 1.0f;
        public float pitchMax = 1.0f;

    	// Start is called before the first frame update
    	void Start()
    	{
    	    if(!voiceSource)
            {
                GameObject inst = new GameObject("Voice");
                inst.transform.SetParent(gameObject.transform);
                inst.transform.position = transform.position + Vector3.up * 0.65f;

                voiceSource = inst.AddComponent<AudioSource>();
                voiceSource.outputAudioMixerGroup = SystemData.Instance.AUDIO_Group_Voice;
                voiceSource.spatialBlend = 0.0f;
                voiceSource.priority = 1;
            }
    	}

    	// Update is called once per frame
    	void Update()
    	{
    	    
    	}

        public void playVoice(AudioClip[] voices, bool canInterrupt = false, float volMult = 1.0f, float pitchMult = 1.0f)
        {
            if (!canInterrupt && voiceSource.isPlaying)
                return;

            if (voices == null || voices.Length == 0)
                return;

            voiceSource.clip = voices[Random.Range(0, voices.Length)];
            voiceSource.volume = volMult;
            voiceSource.pitch = Random.Range(pitchMin * pitchMult, pitchMax * pitchMult);
            voiceSource.Play();
        }

        public void playVoiceDelayed(float delay, AudioClip[] voices, bool canInterrupt = false)
        {
            Timing.RunCoroutine(doDelayedVoice(delay, voices, canInterrupt).CancelWith(gameObject));

        }

        IEnumerator<float> doDelayedVoice(float delay, AudioClip[] voices, bool canInterrupt = false)
        {
            yield return Timing.WaitForSeconds(delay);

            playVoice(voices, canInterrupt);
        }
	}

}
