# Pocket copy of upstream sdram.vhd: pin-registered A/BA/DQ/OE, DQ sampled in an input register (+1 cycle read)
import os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
s = open('../upstream/rtl/mem/sdram.vhd', encoding='latin-1').read()
def rep(a, b):
    global s
    assert s.count(a) == 1, a
    s = s.replace(a, b)
rep('constant READ_WAIT : natural := CAS_LATENCY+BURST_LENGTH;', 'constant READ_WAIT : natural := CAS_LATENCY+BURST_LENGTH+1;')
rep("first_word     <= '1' when wait_counter = CAS_LATENCY ", "first_word     <= '1' when wait_counter = CAS_LATENCY+1 ")
rep('q_reg(31 downto 16) <= sdram_dq;', 'q_reg(31 downto 16) <= dq_in;')
rep('q_reg(15 downto 0) <= sdram_dq;', 'q_reg(15 downto 0) <= dq_in;')
a = s.index('  -- set SDRAM bank')
b = s.index('  -- set SDRAM data mask')
rep(s[a:b], '''  -- pin registers, loaded from the NEXT state so no command latency is added
  pin_regs : process (clk)
    variable nwc : natural range 0 to 16383;
    variable an  : unsigned(addr_reg'range);
  begin
    if rising_edge(clk) then
      dq_in <= sdram_dq;
      if state /= next_state then nwc := 0; else nwc := wait_counter + 1; end if;
      if start = '1' then an := shift_left(resize(addr, addr_reg'length), 1); else an := addr_reg; end if;

      case next_state is
        when ACTIVE | READ | WRITE => ba_r <= an(SDRAM_COL_WIDTH+SDRAM_ROW_WIDTH+SDRAM_BANK_WIDTH-1 downto SDRAM_COL_WIDTH+SDRAM_ROW_WIDTH);
        when others => ba_r <= (others => '0');
      end case;

      case next_state is
        when INIT         => a_r <= "0010000000000";
        when MODE         => a_r <= MODE_REG;
        when ACTIVE       => a_r <= an(SDRAM_COL_WIDTH+SDRAM_ROW_WIDTH-1 downto SDRAM_COL_WIDTH);
        when READ | WRITE => a_r <= "0010" & an(SDRAM_COL_WIDTH-1 downto 0);  -- auto precharge
        when others       => a_r <= (others => '0');
      end case;

      oe_r <= '0';
      if next_state = WRITE and nwc < BURST_LENGTH then
        oe_r <= '1';
        if nwc = 0 then dq_r <= data_reg(DATA_WIDTH-1 downto DATA_WIDTH-SDRAM_DATA_WIDTH);
        else            dq_r <= data_reg(SDRAM_DATA_WIDTH-1 downto 0);
        end if;
      end if;
    end if;
  end process;

  sdram_ba <= ba_r;
  sdram_a  <= a_r;
  sdram_dq <= dq_r when oe_r = '1' else (others => 'Z');

''')
i = s.index('  -- registers\n') if '  -- registers\n' in s else s.index('  -- registers\r\n')
s = s[:i] + '''  signal dq_in, dq_r : std_logic_vector(SDRAM_DATA_WIDTH-1 downto 0);
  signal oe_r : std_logic := '0';
  signal a_r  : unsigned(SDRAM_ADDR_WIDTH-1 downto 0);
  signal ba_r : unsigned(SDRAM_BANK_WIDTH-1 downto 0);

''' + s[i:]
open('sdram_pk.vhd', 'w', encoding='latin-1').write(s)
