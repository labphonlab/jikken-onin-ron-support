from psychopy import visual
from psychopy.hardware import keyboard
from psychopy.sound.backend_ptb import SoundPTB

stim = SoundPTB("vot_step03_30ms.wav")
with visual.Window(fullscr=True, waitBlanking=True) as win:
    kb = keyboard.Keyboard()
    visual.TextStim(win, text="p / b").draw()

    win.callOnFlip(kb.clearEvents)
    win.callOnFlip(kb.clock.reset)
    next_flip = win.getFutureFlipTime(clock="ptb")
    stim.play(when=next_flip)
    win.flip()

    keys = kb.waitKeys(maxWait=3.0, keyList=["p", "b", "escape"],
                       waitRelease=False, clear=False)
    key = keys[0] if keys else None
    status = "no_response"
    if key is not None:
        status = "aborted" if key.name == "escape" else "ok"
    if status == "aborted":
        stim.stop()
    trial = {
        "audio_requested_ptb_s": next_flip,
        "response": key.name if status == "ok" else None,
        "rt_from_flip_s": key.rt if status == "ok" else None,
        "status": status,
    }

print(trial)
