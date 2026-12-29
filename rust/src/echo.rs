//! Windows has an echo canceller of its own, the Voice Capture DSP, and
//! libwebrtc records through it whenever it is there: 16 kHz, mono, and worse
//! at echo than the one inside libwebrtc. Nothing in libwebrtc or
//! flutter_webrtc turns that off. It looks for the DSP once, when it starts,
//! so this process answers that there is none.

use std::ffi::c_void;

use windows::Win32::Foundation::CLASS_E_CLASSNOTAVAILABLE;
use windows::Win32::System::Com::{
    CLSCTX_INPROC_SERVER, CoIncrementMTAUsage, CoRegisterClassObject, IClassFactory,
    IClassFactory_Impl, REGCLS_MULTIPLEUSE,
};
use windows::core::{BOOL, GUID, IUnknown, Ref, Result, implement};

/// CLSID_CWMAudioAEC of wmcodecdsp.h.
const VOICE_CAPTURE_DSP: GUID = GUID::from_u128(0x745057c7_f353_4f2d_a7ee_58434477730e);

#[implement(IClassFactory)]
struct Nothing;

impl IClassFactory_Impl for Nothing_Impl {
    fn CreateInstance(
        &self,
        _outer: Ref<IUnknown>,
        _interface: *const GUID,
        object: *mut *mut c_void,
    ) -> Result<()> {
        if !object.is_null() {
            // SAFETY: COM hands room for one pointer, to be null on failure.
            unsafe { *object = std::ptr::null_mut() };
        }
        Err(CLASS_E_CLASSNOTAVAILABLE.into())
    }

    fn LockServer(&self, _lock: BOOL) -> Result<()> {
        Ok(())
    }
}

/// COM asks the classes a process registered before those of the system, and
/// libwebrtc asks from the multithreaded apartment, so that is where this goes
/// and what it keeps alive for good.
pub(crate) fn hide_system_canceller() -> Result<()> {
    std::thread::spawn(|| {
        // SAFETY: a new thread has no apartment of its own, and belongs to the
        // multithreaded one as soon as that exists.
        unsafe {
            CoIncrementMTAUsage()?;
            let nothing: IClassFactory = Nothing.into();
            CoRegisterClassObject(
                &VOICE_CAPTURE_DSP,
                &nothing,
                CLSCTX_INPROC_SERVER,
                REGCLS_MULTIPLEUSE,
            )?;
        }
        Ok(())
    })
    .join()
    .unwrap_or_else(|_| Err(CLASS_E_CLASSNOTAVAILABLE.into()))
}
