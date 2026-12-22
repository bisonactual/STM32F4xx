# The STM32F446's floating point unit. PlatformIO's stm32cube builder passes no -mfpu or -mfloat-abi, so without this
# every float is done in software. The flags are those of the driver's STM32CubeIDE project (.cproject). They go here
# and not in build_flags because the linker needs them too, and build_flags gives -m options to the compiler only.
Import("env")

fpu = ["-mfpu=fpv4-sp-d16", "-mfloat-abi=hard"]
env.Append(CCFLAGS=fpu, ASFLAGS=fpu, LINKFLAGS=fpu)
