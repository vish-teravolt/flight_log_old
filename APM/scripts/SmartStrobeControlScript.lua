-- Output channel (SERVO9 = 94)
local output_channel = 94

-- RC override channel (RC9)
local rc_override_channel = 9

-- Battery voltage threshold for failsafe (Volts)
local low_voltage_threshold = 10.5

-- PWM values
local PWM_IDLE   = 1200  -- Mode 1: default
local PWM_ARMED  = 1000  -- Mode 2: armed
local PWM_FAIL   = 1800  -- Mode 3: battery failsafe
local PWM_MANUAL = 1900  -- Mode 4: RC override

-- Track last sent PWM
local last_pwm = -1

-- Function to safely set PWM
local function set_pwm(pwm)
    if pwm ~= last_pwm then
        SRV_Channels:set_output_pwm(output_channel, pwm)
        gcs:send_text(6, "Set PWM: " .. pwm)
        last_pwm = pwm
    end
end

-- Main loop
function update()
    local rc_input = rc:get_pwm(rc_override_channel)
    local armed = vehicle.armed

    local voltage = battery:voltage(0)
    local battery_failsafe = (voltage == nil or voltage == 0 or voltage < low_voltage_threshold)

    -- Mode 4: RC override
    if rc_input and rc_input > 1700 then
        set_pwm(PWM_MANUAL)

    -- Mode 3: Battery error or low voltage
    elseif battery_failsafe then
        set_pwm(PWM_FAIL)

    -- Mode 2: Armed
    elseif armed then
        set_pwm(PWM_ARMED)

    -- Mode 1: Default
    else
        set_pwm(PWM_IDLE)
    end

    return update, 1000  -- Repeat every 1 second
end

return update()