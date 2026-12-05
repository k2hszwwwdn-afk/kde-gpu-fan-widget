import ctypes
import sys

# Prints "<fan RPM>, <fan percent>" for GPU 0 using NVML directly.
class FanSpeedInfo(ctypes.Structure):
    _fields_ = [("version", ctypes.c_uint), ("fan", ctypes.c_uint), ("speed", ctypes.c_uint)]

nvml = ctypes.CDLL("libnvidia-ml.so.1")
nvml.nvmlInit_v2()
handle = ctypes.c_void_p()
nvml.nvmlDeviceGetHandleByIndex_v2(ctypes.c_uint(0), ctypes.byref(handle))
info = FanSpeedInfo()
info.version = ctypes.sizeof(FanSpeedInfo) | (1 << 24)
info.fan = 0
rc = nvml.nvmlDeviceGetFanSpeedRPM(handle, ctypes.byref(info))
percent = ctypes.c_uint()
nvml.nvmlDeviceGetFanSpeed_v2(handle, ctypes.c_uint(0), ctypes.byref(percent))
nvml.nvmlShutdown()
if rc != 0:
    sys.exit(1)
print("%d, %d" % (info.speed, percent.value))
