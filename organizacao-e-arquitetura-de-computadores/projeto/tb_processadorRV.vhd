library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use std.env.all;

entity tb_nucleo_imm_professor is
end entity tb_nucleo_imm_professor;

architecture sim of tb_nucleo_imm_professor is
    signal clk, reset : std_logic := '0';
    signal pcAtual, instrucao : std_logic_vector(31 downto 0);
    signal debugRegAddr : std_logic_vector(4 downto 0) := (others => '0');
    signal debugRegData : std_logic_vector(31 downto 0);
    signal debugMemAddr : std_logic_vector(31 downto 0) := x"00002000";
    signal debugMemData : std_logic_vector(31 downto 0);
begin
    clk <= not clk after 5 ns;

    dut : entity work.processadorRV
        generic map (
            ARQUIVO_MEMORIA => "memoria_nucleo_imm_professor.hex"
        )
        port map (
            clk => clk,
            reset => reset,
            pcAtual => pcAtual,
            instrucao => instrucao,
            debugRegAddr => debugRegAddr,
            debugRegData => debugRegData,
            debugMemAddr => debugMemAddr,
            debugMemData => debugMemData
        );

    estimulos : process
        procedure verifica_registro(
            constant endereco : in natural;
            constant esperado : in std_logic_vector(31 downto 0)
        ) is
        begin
            debugRegAddr <= std_logic_vector(to_unsigned(endereco, debugRegAddr'length));
            wait for 1 ns;
            assert debugRegData = esperado
                report "Valor incorreto no registrador x" & integer'image(endereco)
                severity failure;
        end procedure;

        procedure verifica_memoria(
            constant endereco : in std_logic_vector(31 downto 0);
            constant esperado : in std_logic_vector(31 downto 0)
        ) is
        begin
            debugMemAddr <= endereco;
            wait for 1 ns;
            assert debugMemData = esperado
                report "Valor incorreto na memoria no endereco " & integer'image(to_integer(unsigned(endereco)))
                severity failure;
        end procedure;
    begin
        reset <= '1';
        wait for 20 ns;
        reset <= '0';

        -- Confere AUIPC antes de a secao Imm sobrescrever a0 e a1.
        wait until pcAtual = x"00000008" and instrucao = x"00002597";
        wait for 1 ns;
        debugRegAddr <= std_logic_vector(to_unsigned(10, debugRegAddr'length));
        wait for 1 ns;
        assert debugRegData = x"00002000"
            report "AUIPC: valor incorreto em a0"
            severity failure;

        wait until pcAtual = x"0000000C" and instrucao = x"00002437";
        wait for 1 ns;
        debugRegAddr <= std_logic_vector(to_unsigned(11, debugRegAddr'length));
        wait for 1 ns;
        assert debugRegData = x"00002004"
            report "AUIPC: valor incorreto em a1"
            severity failure;

        -- Aguarda o jal x0,0 acrescentado depois do trecho do professor.
        wait until instrucao = x"0000006F" for 20 us;
        assert instrucao = x"0000006F"
            report "Timeout: o programa nao chegou ao fim do teste"
            severity failure;
        wait for 10 ns;

        verifica_registro(0,  x"00000000");
        verifica_registro(1,  x"00000050"); -- ra
        verifica_registro(5,  x"00000000"); -- t0 apos BEQ/BNE
        verifica_registro(6,  x"00000001"); -- t1
        verifica_registro(8,  x"00000001"); -- s0 = SLT
        verifica_registro(9,  x"00000000"); -- s1 = SLT
        verifica_registro(10, x"000000FF"); -- a0 = ORI
        verifica_registro(11, x"000000F0"); -- a1 = ANDI
        verifica_registro(12, x"FFFFFF00"); -- a2 = XORI
        verifica_registro(13, x"000007FF"); -- a3 = ORI
        verifica_registro(18, x"FFFFFFFE"); -- s2 = SUB
        verifica_registro(19, x"00000002"); -- s3 = SUB
        verifica_registro(20, x"000007F0"); -- s4 = ADDI
        verifica_registro(21, x"000000FF"); -- s5 = ADDI
        verifica_registro(22, x"000000F0"); -- s6 = AND
        verifica_registro(23, x"000007FF"); -- s7 = OR
        verifica_registro(24, x"0000070F"); -- s8 = XOR
        verifica_registro(28, x"FFFFFFFE"); -- t3: SUB no subprocedimento

        verifica_memoria(x"00002000", x"0000000F");
        verifica_memoria(x"00002004", x"0000003F");
        verifica_memoria(x"00002008", x"0000004E");

        report "PASSOU: trecho do professor, nucleo obrigatorio e Grupo Imm" severity note;
        stop;
        wait;
    end process;
end architecture sim;
