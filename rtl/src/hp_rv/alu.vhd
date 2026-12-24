
-- alu_control -> alu


library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
 

entity alu is
    generic(DATA_WIDTH: integer := 32);

    port(
        control: in std_logic_vector(2 downto 0);
        left_operand: in std_logic_vector(DATA_WIDTH-1 downto 0);
        right_operand: in std_logic_vector(DATA_WIDTH-1 downto 0);

        daq_fct: in std_logic_vector(6 downto 0);
        daq_op1: in std_logic_vector(31 downto 0);

        dio_inputs          : in std_logic_vector(31 downto 0);
        dio_directions      : in std_logic_vector(31 downto 0);
        dio_outputs         : in std_logic_vector(31 downto 0);
        dio_inputs_filter   : in std_logic_vector(31 downto 0);
        dio_neg_mask        : in std_logic_vector(31 downto 0);
        dio_and_mask        : in std_logic_vector(31 downto 0);
        dio_or_mask         : in std_logic_vector(31 downto 0);
        dio_xor_mask        : in std_logic_vector(31 downto 0);

        -- PWM registers
        pwm_31              : in std_logic_vector(31 downto 0);
        pwm_30              : in std_logic_vector(31 downto 0);
        pwm_29              : in std_logic_vector(31 downto 0);
        pwm_28              : in std_logic_vector(31 downto 0);
        pwm_27              : in std_logic_vector(31 downto 0);
        pwm_26              : in std_logic_vector(31 downto 0);
        pwm_25              : in std_logic_vector(31 downto 0);
        pwm_24              : in std_logic_vector(31 downto 0);
        pwm_23              : in std_logic_vector(31 downto 0);
        pwm_22              : in std_logic_vector(31 downto 0);
        pwm_21              : in std_logic_vector(31 downto 0);
        pwm_20              : in std_logic_vector(31 downto 0);
        pwm_19              : in std_logic_vector(31 downto 0);
        pwm_18              : in std_logic_vector(31 downto 0);
        pwm_17              : in std_logic_vector(31 downto 0);
        pwm_16              : in std_logic_vector(31 downto 0);
        pwm_15              : in std_logic_vector(31 downto 0);
        pwm_14              : in std_logic_vector(31 downto 0);
        pwm_13              : in std_logic_vector(31 downto 0);
        pwm_12              : in std_logic_vector(31 downto 0);
        pwm_11              : in std_logic_vector(31 downto 0);
        pwm_10              : in std_logic_vector(31 downto 0);
        pwm_09              : in std_logic_vector(31 downto 0);
        pwm_08              : in std_logic_vector(31 downto 0);
        pwm_07              : in std_logic_vector(31 downto 0);
        pwm_06              : in std_logic_vector(31 downto 0);
        pwm_05              : in std_logic_vector(31 downto 0);
        pwm_04              : in std_logic_vector(31 downto 0);
        pwm_03              : in std_logic_vector(31 downto 0);
        pwm_02              : in std_logic_vector(31 downto 0);
        pwm_01              : in std_logic_vector(31 downto 0);
        pwm_00              : in std_logic_vector(31 downto 0);

        DAQ_US_TS : in std_logic_vector(31 downto 0);

        pwms_outs_sel : in std_logic_vector(31 downto 0);

        zero: out std_logic;
        result: out std_logic_vector(DATA_WIDTH-1 downto 0)
    );
end alu;

architecture behavioral of alu is

    signal alu_result: std_logic_vector(DATA_WIDTH-1 downto 0);
    signal res_L: std_logic_vector(DATA_WIDTH-1 downto 0);
    signal res_R: std_logic_vector(DATA_WIDTH-1 downto 0);
    constant ALU_AND: std_logic_vector(2 downto 0) := "000"; --0
    constant ALU_OR: std_logic_vector(2 downto 0) := "001";  --1
    constant ALU_ADD: std_logic_vector(2 downto 0) := "010"; --2
    constant ALU_SUB: std_logic_vector(2 downto 0) := "110"; --6
    constant ALU_SLL: std_logic_vector(2 downto 0) := "011"; --3  
    constant ALU_SRL: std_logic_vector(2 downto 0) := "101";  --5 
    constant ALU_XOR: std_logic_vector(2 downto 0) := "100";  --4 
    constant ALU_DAQ: std_logic_vector(2 downto 0) := "111"; --4 
    constant CONST_0: std_logic_vector(31 downto 0):= x"00000000";
    constant REG_LIM: natural:= 31;

    constant F7_DAQ_GET_DIOS_DIR  : std_logic_vector(6 downto 0) := "1100000";  -- 0x60
    constant F7_DAQ_GET_DIOS_NEGS : std_logic_vector(6 downto 0) := "1100001";  -- 0x61
    constant F7_DAQ_GET_DIOS_FILT : std_logic_vector(6 downto 0) := "1100010";  -- 0x62
    constant F7_DAQ_GET_DIOS_OUTS : std_logic_vector(6 downto 0) := "1100011";  -- 0x63
    constant F7_DAQ_GET_DIOS_PWMO : std_logic_vector(6 downto 0) := "1100100";  -- 0x64
    constant F7_DAQ_GET_DIOS_DIOS : std_logic_vector(6 downto 0) := "1100101";  -- 0x65
    constant F7_DAQ_GET_DIOS_PWMS : std_logic_vector(6 downto 0) := "1100110";  -- 0x66

    constant F7_DAQ_START_SEND_TO_PC  : std_logic_vector(6 downto 0) := "1110000";  -- 0x70
    constant F7_DAQ_STOP_SEND_TO_PC   : std_logic_vector(6 downto 0) := "1110001";  -- 0x71
    constant F7_DAQ_START_SEND_TO_RAM : std_logic_vector(6 downto 0) := "1110010";  -- 0x72
    constant F7_DAQ_STOP_SEND_TO_RAM  : std_logic_vector(6 downto 0) := "1110011";  -- 0x73
begin

    shift_unit: entity work.shift_module 
        port map (
            op1 => left_operand,
            op2 => right_operand,
            res_L => res_L,
            res_R => res_R
        );

    process(control, left_operand, right_operand, res_L, res_R)
    begin
        case control is
            when ALU_DAQ => 
                case daq_fct is
                    when F7_DAQ_GET_DIOS_DIR  => alu_result <= dio_directions;
                    when F7_DAQ_GET_DIOS_NEGS => alu_result <= dio_neg_mask;
                    when F7_DAQ_GET_DIOS_FILT => alu_result <= dio_inputs_filter;
                    when F7_DAQ_GET_DIOS_OUTS => alu_result <= dio_outputs;
                    when F7_DAQ_GET_DIOS_PWMO => alu_result <= pwms_outs_sel;
                    when F7_DAQ_GET_DIOS_DIOS => alu_result <= dio_inputs;
                    
                    when F7_DAQ_START_SEND_TO_PC  => alu_result <= DAQ_US_TS;
                    when F7_DAQ_STOP_SEND_TO_PC   => alu_result <= DAQ_US_TS;
                    when F7_DAQ_START_SEND_TO_RAM => alu_result <= DAQ_US_TS;
                    when F7_DAQ_STOP_SEND_TO_RAM  => alu_result <= DAQ_US_TS;
                    
                    when F7_DAQ_GET_DIOS_PWMS => 
                        case daq_op1(4 downto 0) is 
                            when  5d"0"  => alu_result <= pwm_00;
                            when  5d"0"  => alu_result <= pwm_00;
                            when  5d"1"  => alu_result <= pwm_01;
                            when  5d"2"  => alu_result <= pwm_02;
                            when  5d"3"  => alu_result <= pwm_03;
                            when  5d"4"  => alu_result <= pwm_04;
                            when  5d"5"  => alu_result <= pwm_05;
                            when  5d"6"  => alu_result <= pwm_06;
                            when  5d"7"  => alu_result <= pwm_07;
                            when  5d"8"  => alu_result <= pwm_08;
                            when  5d"9"  => alu_result <= pwm_09;
                            when  5d"10" => alu_result <= pwm_10;
                            when  5d"11" => alu_result <= pwm_11;
                            when  5d"12" => alu_result <= pwm_12;
                            when  5d"13" => alu_result <= pwm_13;
                            when  5d"14" => alu_result <= pwm_14;
                            when  5d"15" => alu_result <= pwm_15;
                            when  5d"16" => alu_result <= pwm_16;
                            when  5d"17" => alu_result <= pwm_17;
                            when  5d"18" => alu_result <= pwm_18;
                            when  5d"19" => alu_result <= pwm_19;
                            when  5d"20" => alu_result <= pwm_20;
                            when  5d"21" => alu_result <= pwm_21;
                            when  5d"22" => alu_result <= pwm_22;
                            when  5d"23" => alu_result <= pwm_23;
                            when  5d"24" => alu_result <= pwm_24;
                            when  5d"25" => alu_result <= pwm_25;
                            when  5d"26" => alu_result <= pwm_26;
                            when  5d"27" => alu_result <= pwm_27;
                            when  5d"28" => alu_result <= pwm_28;
                            when  5d"29" => alu_result <= pwm_29;
                            when  5d"30" => alu_result <= pwm_30;
                            when  5d"31" => alu_result <= pwm_31;
                            when others  => alu_result <= (others => '0');

            when ALU_AND => 
                alu_result <= left_operand and right_operand;
            when ALU_OR => 
                alu_result <= left_operand or right_operand;
            when ALU_ADD =>
                alu_result <= std_logic_vector(signed(left_operand) + signed(right_operand));
            when ALU_SUB => 
                alu_result <= std_logic_vector(signed(left_operand) - signed(right_operand));
            when ALU_SLL => 
                alu_result <= res_L;
            when ALU_SRL => 
                alu_result <= res_R;
            when ALU_XOR => 
                alu_result <= left_operand xor right_operand;
            when others => 
                alu_result <= left_operand and right_operand;
        end case;
    end process;

    result <= alu_result;
    zero <= '1' when signed(alu_result) = 0 else '0';

end behavioral;


