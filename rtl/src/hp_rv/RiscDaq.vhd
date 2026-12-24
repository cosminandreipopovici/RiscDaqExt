library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.common.all;


entity RiscDaq is
    generic (
        PROGRAM_ADDRESS_WIDTH: natural := 12;
        DATA_ADDRESS_WIDTH: natural := 12;
        CPU_DATA_WIDTH: natural := 32
    );
    
    port (
        clk: in std_logic;
        reset_n: in std_logic; 
        --redundant: out std_logic;
        can_rx: in std_logic;
        can_tx: out std_logic;
        uart_rx: in std_logic;
        uart_tx: out std_logic;
        --pwms_out:out std_logic_vector(31 downto 0);

        --reset_out: out std_logic;

        -- MII Ethernet PHY
        MII_REF_CLK_25M : out   std_logic;
        MII_RST_N       : out   std_logic;
        MII_COL         : in    std_logic;
        MII_CRS         : in    std_logic;
        MII_RX_CLK      : in    std_logic;
        MII_CRS_DV      : in    std_logic;
        MII_RXD         : in    std_logic_vector(3 downto 0);
        MII_RXERR       : in    std_logic;
        MII_TX_CLK      : in    std_logic;
        MII_TXEN        : out   std_logic;
        MII_TXD         : out   std_logic_vector(3 downto 0);
        MII_MDC         : out   std_logic;
        MII_MDIO        : inout std_logic;

        -- DDR3
        ddr3_dq         : inout std_logic_vector(15 downto 0);
        ddr3_dqs_n      : inout std_logic_vector(1 downto 0);
        ddr3_dqs_p      : inout std_logic_vector(1 downto 0);
        ddr3_addr       : out   std_logic_vector(13 downto 0);
        ddr3_ba         : out   std_logic_vector(2 downto 0);
        ddr3_ras_n      : out   std_logic;
        ddr3_cas_n      : out   std_logic;
        ddr3_we_n       : out   std_logic;
        ddr3_reset_n    : out   std_logic;
        ddr3_ck_p       : out   std_logic_vector(0 downto 0);
        ddr3_ck_n       : out   std_logic_vector(0 downto 0);
        ddr3_cke        : out   std_logic_vector(0 downto 0);
        ddr3_cs_n       : out   std_logic_vector(0 downto 0);
        ddr3_dm         : out   std_logic_vector(1 downto 0);
        ddr3_odt        : out   std_logic_vector(0 downto 0);

        -- Misc
        --led             : out   std_logic;

        -- QSPI
        qspi_cs         : out   std_logic;
        qspi_dq         : inout std_logic_vector(1 downto 0);

        -- General-purpose I/O
        dio             : inout std_logic_vector(31 downto 0)   
    );
end RisCanFd;

architecture structural of RisCanFd is
    
    signal program_address: std_logic_vector(PROGRAM_ADDRESS_WIDTH-1 downto 0);
    signal program_data: std_logic_vector(INSTRUCTION_WIDTH-1 downto 0);
    
    signal dbg_prog_write_en: std_logic;
    signal dbg_prog_address: std_logic_vector(DATA_ADDRESS_WIDTH-1 downto 0);
    signal dbg_prog_read: std_logic_vector(CPU_DATA_WIDTH-1 downto 0);
    signal dbg_prog_write: std_logic_vector(CPU_DATA_WIDTH-1 downto 0);
   
    signal data_write_en: std_logic;
    signal data_address: std_logic_vector(DATA_ADDRESS_WIDTH-1 downto 0);
    signal data_read: std_logic_vector(CPU_DATA_WIDTH-1 downto 0);
    signal data_write: std_logic_vector(CPU_DATA_WIDTH-1 downto 0);    

    signal dbg_data_write_en: std_logic;
    signal dbg_data_address: std_logic_vector(DATA_ADDRESS_WIDTH-1 downto 0);
    signal dbg_data_read: std_logic_vector(CPU_DATA_WIDTH-1 downto 0);
    signal dbg_data_write: std_logic_vector(CPU_DATA_WIDTH-1 downto 0);
    
    signal can_data_write_en: std_logic;
    signal can_data_address: std_logic_vector(DATA_ADDRESS_WIDTH-1 downto 0);
    signal can_data_write: std_logic_vector(CPU_DATA_WIDTH-1 downto 0); 

    signal pwm_data_write_en: std_logic;
    signal pwm_data_address: std_logic_vector(DATA_ADDRESS_WIDTH-1 downto 0);
    signal pwm_data_write: std_logic_vector(CPU_DATA_WIDTH-1 downto 0); 
     
    signal reset_n_neg: std_logic;
    signal reset_out_riscv: std_logic;
    signal reset_for_riscv: std_logic; 
    
    signal dbg_data_address_OUT: std_logic_vector(15 downto 0);
    signal dbg_prog_address_OUT: std_logic_vector(15 downto 0);
    
begin

    reset_n_neg <= (not reset_n);
    reset_for_riscv <= not(reset_n_neg or reset_out_riscv);
    --reset_out <= not (reset_for_riscv);
    
    dbg_data_address <= dbg_data_address_OUT(DATA_ADDRESS_WIDTH-1 downto 0);
    dbg_prog_address <= dbg_prog_address_OUT(PROGRAM_ADDRESS_WIDTH-1 downto 0);
    
    RiscDaq_CPU: entity work.ph_risc_v 
        generic map (
            PROGRAM_ADDRESS_WIDTH => PROGRAM_ADDRESS_WIDTH,
            DATA_ADDRESS_WIDTH => DATA_ADDRESS_WIDTH,
            CPU_DATA_WIDTH => CPU_DATA_WIDTH,
            REGISTER_FILE_ADDRESS_WIDTH => 5
        )
        port map (
            clk => clk,
            reset_n => reset_for_riscv,
            program_read => program_data,
            pc => program_address,

            data_address => data_address,
            data_read => data_read,
            data_write_en => data_write_en,
            data_write => data_write,

            can_tx => can_tx,
            can_rx => can_rx,

            can_data_write_en => can_data_write_en,
            can_data_address => can_data_address,
            can_data_write => can_data_write,

            pwm_data_write_en => pwm_data_write_en,
            pwm_data_address => pwm_data_address,
            pwm_data_write => pwm_data_write,
            --pwms_out => pwms_out,
            gpo_out => open,
            dis_out => open,
            
            MII_REF_CLK_25M  => MII_REF_CLK_25M,
            MII_RST_N        => MII_RST_N,
            MII_COL          => MII_COL,
            MII_CRS          => MII_CRS,
            MII_RX_CLK       => MII_RX_CLK,
            MII_CRS_DV       => MII_CRS_DV,
            MII_RXD          => MII_RXD,
            MII_RXERR        => MII_RXERR,
            MII_TX_CLK       => MII_TX_CLK,
            MII_TXEN         => MII_TXEN,
            MII_TXD          => MII_TXD,
            MII_MDC          => MII_MDC,
            MII_MDIO         => MII_MDIO,

            ddr3_dq          => ddr3_dq,
            ddr3_dqs_n       => ddr3_dqs_n,
            ddr3_dqs_p       => ddr3_dqs_p,
            ddr3_addr        => ddr3_addr,
            ddr3_ba          => ddr3_ba,
            ddr3_ras_n       => ddr3_ras_n,
            ddr3_cas_n       => ddr3_cas_n,
            ddr3_we_n        => ddr3_we_n,
            ddr3_reset_n     => ddr3_reset_n,
            ddr3_ck_p        => ddr3_ck_p,
            ddr3_ck_n        => ddr3_ck_n,
            ddr3_cke         => ddr3_cke,
            ddr3_cs_n        => ddr3_cs_n,
            ddr3_dm          => ddr3_dm,
            ddr3_odt         => ddr3_odt,

            led              => open,

            qspi_cs          => qspi_cs,     
            qspi_dq          => qspi_dq,
            dio              => dio,
        );
    
    Program_Memory: entity work.program_memory 
        generic map (
                ADDRESS_WIDTH => PROGRAM_ADDRESS_WIDTH,
                DATA_WIDTH => INSTRUCTION_WIDTH
            )    
        port map (
            clk => clk,
            write_en => '0',
            write_data => (others => '0'),
            address => program_address,
            read_data => program_data,
            dbg_write_en => dbg_prog_write_en,
            dbg_write_data => dbg_prog_write,
            dbg_address => dbg_prog_address,
            dbg_read_data => dbg_prog_read 
        );

    Data_Memory: entity work.data_memory 
        generic map (
            ADDRESS_WIDTH => DATA_ADDRESS_WIDTH,
            DATA_WIDTH => CPU_DATA_WIDTH
        )
        port map (
            clk => clk,
            write_en => data_write_en,
            write_data => data_write,
            address => data_address,
            read_data => data_read,
            dbg_write_en => dbg_data_write_en,
            dbg_write_data => dbg_data_write,
            dbg_address => dbg_data_address,
            dbg_read_data => dbg_data_read,
            can_write_en => can_data_write_en,
            can_write_data => can_data_write,
            can_address => can_data_address,
            pwm_write_en => pwm_data_write_en,
            pwm_address => pwm_data_address,
            pwm_write_data => pwm_data_write
        );
    
    Uart_Debugger: entity work.UartDebugger
        port map (
            reset => reset_n_neg,
            clock => clk,
            uart_tx => uart_tx,
            uart_rx => uart_rx,
            reset_out_riscv => reset_out_riscv,
            datamem_enbl => dbg_data_write_en,
            datamem_addr => dbg_data_address_OUT,
            datamem_wdat => dbg_data_write,
            datamem_rdat => dbg_data_read,
            progmem_enbl => dbg_prog_write_en,
            progmem_addr => dbg_prog_address_OUT,
            progmem_wdat => dbg_prog_write,
            progmem_rdat => dbg_prog_read
        );

end structural;