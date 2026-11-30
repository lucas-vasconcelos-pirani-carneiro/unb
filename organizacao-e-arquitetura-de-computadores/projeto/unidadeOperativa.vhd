library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity unidadeOperativa is
    generic (
        ARQUIVO_MEMORIA : string := "memoria.hex"
    );
    port (
        clk, reset       : in  std_logic;

        -- Sinais vindos do controle multiciclo
        IouD              : in  std_logic;
        LeMem             : in  std_logic;
        EscreveMem        : in  std_logic;
        EscreveIR         : in  std_logic;
        EscrevePC         : in  std_logic;
        EscrevePCCond     : in  std_logic;
        OrigPC            : in  std_logic;
        UlaOp             : in  std_logic_vector(1 downto 0);
        OrigAULA          : in  std_logic_vector(1 downto 0);
        OrigBULA          : in  std_logic_vector(1 downto 0);
        EscrevePCB        : in  std_logic;
        EscreveReg        : in  std_logic;
        Mem2Reg           : in  std_logic_vector(1 downto 0);

        -- Instrução para o sequenciador e sinais de observação
        opcode            : out std_logic_vector(6 downto 0);
        instrucao         : out std_logic_vector(31 downto 0);
        pcAtual           : out std_logic_vector(31 downto 0);
        debugRegAddr      : in  std_logic_vector(4 downto 0);
        debugRegData      : out std_logic_vector(31 downto 0);
        debugMemAddr      : in  std_logic_vector(31 downto 0);
        debugMemData      : out std_logic_vector(31 downto 0)
    );
end entity unidadeOperativa;

architecture estrutural of unidadeOperativa is
    constant OP_AUIPC : std_logic_vector(6 downto 0) := "0010111";

    signal pc, pcback, ir, regA, regB : std_logic_vector(31 downto 0) := (others => '0');
    signal mdr, saidaULA : std_logic_vector(31 downto 0) := (others => '0');
    signal regRead1, regRead2 : std_logic_vector(31 downto 0);
    signal imediato : signed(31 downto 0);
    signal operandoA, operandoB : std_logic_vector(31 downto 0);
    signal resultadoULA, entradaPC, dadoEscrita : std_logic_vector(31 downto 0);
    signal enderecoMemoria, dadoMemoria : std_logic_vector(31 downto 0);
    signal codigoULA : std_logic_vector(3 downto 0);
    signal auipcSel : std_logic;
    signal condULA, habilitaPC : std_logic;

begin
    opcode    <= ir(6 downto 0);
    instrucao <= ir;
    pcAtual   <= pc;
    auipcSel  <= '1' when ir(6 downto 0) = OP_AUIPC else '0';

    -- Banco de registradores: rs1=IR[19:15], rs2=IR[24:20], rd=IR[11:7].
    banco : entity work.xregs
        generic map (WSIZE => 32)
        port map (
            clk => clk,
            wren => EscreveReg,
            rs1 => ir(19 downto 15),
            rs2 => ir(24 downto 20),
            rd => ir(11 downto 7),
            data => dadoEscrita,
            ro1 => regRead1,
            ro2 => regRead2,
            debugAddr => debugRegAddr,
            debugData => debugRegData
        );

    geradorImediato : entity work.genImm32
        port map (
            instr => ir,
            imm32 => imediato
        );

    controleULA : entity work.aluControl
        port map (
            ulaOp => UlaOp,
            opcode => ir(6 downto 0),
            funct7 => ir(30),
            auipcIn => auipcSel,
            funct3 => ir(14 downto 12),
            opOut => codigoULA
        );

    unidadeULA : entity work.ulaRV
        generic map (WSIZE => 32)
        port map (
            opcode => codigoULA,
            A => operandoA,
            B => operandoB,
            Z => resultadoULA,
            cond => condULA
        );

    memoria : entity work.memoriaRV
        generic map (INIT_FILE => ARQUIVO_MEMORIA)
        port map (
            clk => clk,
            endereco => enderecoMemoria,
            escrita => EscreveMem,
            dadoIn => regB,
            dadoOut => dadoMemoria,
            enderecoDebug => debugMemAddr,
            dadoDebug => debugMemData
        );

    enderecoMemoria <= pc when IouD = '0' else saidaULA;

    with OrigAULA select operandoA <=
        pcback               when "00",
        regA                 when "01",
        pc                   when "10",
        (others => '0')      when others;

    with OrigBULA select operandoB <=
        regB                         when "00",
        x"00000004"                  when "01",
        std_logic_vector(imediato)   when "10",
        std_logic_vector(shift_left(imediato, 1)) when "11",
        (others => '0')              when others;

    with OrigPC select entradaPC <=
        resultadoULA when '0',
        saidaULA     when others;

    with Mem2Reg select dadoEscrita <=
        saidaULA when "00",
        pc       when "01",
        mdr      when "10",
        (others => '0') when others;

    -- EscrevePCCond é qualificado pelo resultado de comparação da ULA.
    habilitaPC <= EscrevePC or (EscrevePCCond and condULA);

    -- PC e registradores auxiliares. JALR exige alvo alinhado em 2 bytes;
    -- limpar bit 0 também preserva os demais caminhos, cujos alvos já têm bit 0=0.
    process(clk, reset)
    begin
        if reset = '1' then
            pc       <= (others => '0');
            pcback   <= (others => '0');
            ir       <= (others => '0');
            regA     <= (others => '0');
            regB     <= (others => '0');
            mdr      <= (others => '0');
            saidaULA <= (others => '0');
        elsif rising_edge(clk) then
            regA     <= regRead1;
            regB     <= regRead2;
            saidaULA <= resultadoULA;

            if EscrevePCB = '1' then
                pcback <= pc;
            end if;
            if EscreveIR = '1' then
                ir <= dadoMemoria;
            end if;
            if LeMem = '1' and IouD = '1' then
                mdr <= dadoMemoria;
            end if;
            if habilitaPC = '1' then
                pc <= entradaPC(31 downto 1) & '0';
            end if;
        end if;
    end process;
end architecture estrutural;
