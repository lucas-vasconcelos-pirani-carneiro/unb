library ieee;
use ieee.std_logic_1164.all;

entity aluControl is
    port (
        ulaOp : in std_logic_vector(1 downto 0);
        opcode : in std_logic_vector(6 downto 0);
        funct7 : in std_logic;
        auipcIn : in std_logic;
        funct3 : in std_logic_vector(2 downto 0);
        opOut : out std_logic_vector(3 downto 0)
    );
end entity aluControl;

architecture behavior of aluControl is
begin
    process (ulaOp, opcode, funct7, funct3, auipcIn)
    begin
        case ulaOp is
            when "01" =>
                opOut <= "0001"; -- SUB

            when "00" =>
                opOut <= "0000"; -- ADD

            when "11" =>
                if auipcIn = '1' then
                    opOut <= "1111"; -- AUIPC: soma A + B
                else
                    opOut <= "1110"; -- LUI: passa B
                end if;

            when "10" =>
                case opcode is
                    when "0110011" => -- instruções tipo R
                        case funct3 is
                            when "000" =>
                                if funct7 = '1' then opOut <= "0001";
                                else opOut <= "0000"; end if;
                            when "001" => opOut <= "0101";
                            when "010" => opOut <= "1000";
                            when "011" => opOut <= "1001";
                            when "100" => opOut <= "0100";
                            when "101" =>
                                if funct7 = '1' then opOut <= "0111";
                                else opOut <= "0110"; end if;
                            when "110" => opOut <= "0011";
                            when "111" => opOut <= "0010";
                            when others => opOut <= "0000";
                        end case;

                    when "0010011" => -- instruções tipo I aritméticas/lógicas
                        case funct3 is
                            when "000" => opOut <= "0000";
                            when "001" => opOut <= "0101";
                            when "010" => opOut <= "1000";
                            when "011" => opOut <= "1001";
                            when "100" => opOut <= "0100"; -- XORI
                            when "101" =>
                                if funct7 = '1' then opOut <= "0111";
                                else opOut <= "0110"; end if;
                            when "110" => opOut <= "0011"; -- ORI
                            when "111" => opOut <= "0010"; -- ANDI
                            when others => opOut <= "0000";
                        end case;

                    when "1100011" => -- branches
                        case funct3 is
                            when "000" => opOut <= "1100"; -- BEQ
                            when "001" => opOut <= "1101"; -- BNE
                            when "100" => opOut <= "1000"; -- BLT
                            when "101" => opOut <= "1010"; -- BGE
                            when "110" => opOut <= "1001"; -- BLTU
                            when "111" => opOut <= "1011"; -- BGEU
                            when others => opOut <= "0000";
                        end case;

                    when others => opOut <= "0000";
                end case;

            when others =>
                opOut <= "0000";
        end case;
    end process;
end behavior;
