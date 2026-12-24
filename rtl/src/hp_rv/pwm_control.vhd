library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity pwm_control is
    Port ( id_ex_reg_control_pwm_enb : in STD_LOGIC;
           id_ex_reg_control_pwm_fct : in STD_LOGIC_VECTOR (6 downto 0);
           ex_control_pwm_enb : out STD_LOGIC;
           ex_control_pwm_fct : out STD_LOGIC_VECTOR (6 downto 0));
end pwm_control;

architecture Behavioral of pwm_control is

begin
pwm_ctl: process (id_ex_reg_control_pwm_enb, id_ex_reg_control_pwm_fct) is

    begin   
        ex_control_pwm_enb <= id_ex_reg_control_pwm_enb; 
        
        if id_ex_reg_control_pwm_enb = '1' then
            ex_control_pwm_fct <= id_ex_reg_control_pwm_fct;
        else
            ex_control_pwm_fct <= "0000000";    
        end if;
    end process pwm_ctl;

end Behavioral;