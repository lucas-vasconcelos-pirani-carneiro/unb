library IEEE;
use IEEE.std_logic_1164.all;

entity controleMulticiclo is
    port (
        clk, reset       : in  std_logic;
        opcode           : in  std_logic_vector(6 downto 0);

        -- Controle da unidade operativa
        IouD              : out std_logic;
        LeMem             : out std_logic;
        EscreveMem        : out std_logic;
        EscreveIR         : out std_logic;
        EscrevePC         : out std_logic;
        EscrevePCCond     : out std_logic;
        OrigPC            : out std_logic;
        UlaOp             : out std_logic_vector(1 downto 0);
        OrigAULA          : out std_logic_vector(1 downto 0);
        OrigBULA          : out std_logic_vector(1 downto 0);
        EscrevePCB        : out std_logic;
        EscreveReg        : out std_logic;
        Mem2Reg           : out std_logic_vector(1 downto 0)
    );
end entity controleMulticiclo;

architecture rtl of controleMulticiclo is
    type estado_t is (
        FETCH, DECODE,
        MEM_ADDR, MEM_READ, MEM_WB, MEM_WRITE,
        R_EXEC, REG_WB,
        BRANCH, JUMP,
        IMM_EXEC, JALR_EXEC, JALR_WB,
        AUIPC_EXEC, LUI_EXEC
    );

    signal estado_atual, proximo_estado : estado_t := FETCH;

    constant OP_LOAD   : std_logic_vector(6 downto 0) := "0000011";
    constant OP_IMM    : std_logic_vector(6 downto 0) := "0010011";
    constant OP_AUIPC  : std_logic_vector(6 downto 0) := "0010111";
    constant OP_STORE  : std_logic_vector(6 downto 0) := "0100011";
    constant OP_REG    : std_logic_vector(6 downto 0) := "0110011";
    constant OP_LUI    : std_logic_vector(6 downto 0) := "0110111";
    constant OP_BRANCH : std_logic_vector(6 downto 0) := "1100011";
    constant OP_JALR   : std_logic_vector(6 downto 0) := "1100111";
    constant OP_JAL    : std_logic_vector(6 downto 0) := "1101111";

begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                estado_atual <= FETCH;
            else
                estado_atual <= proximo_estado;
            end if;
        end if;
    end process;

    process(estado_atual, opcode)
    begin
        -- Defaults: nenhuma escrita/leitura e operação segura.
        IouD          <= '0';
        LeMem         <= '0';
        EscreveMem    <= '0';
        EscreveIR     <= '0';
        EscrevePC     <= '0';
        EscrevePCCond <= '0';
        OrigPC        <= '0';
        UlaOp         <= "00";
        OrigAULA      <= "00";
        OrigBULA      <= "00";
        EscrevePCB    <= '0';
        EscreveReg    <= '0';
        Mem2Reg       <= "00";
        proximo_estado <= FETCH;

        case estado_atual is
            when FETCH =>
                -- IR <- Mem[PC], PCback <- PC, PC <- PC + 4.
                LeMem      <= '1';
                EscreveIR  <= '1';
                OrigAULA   <= "10"; -- PC
                OrigBULA   <= "01"; -- constante 4
                UlaOp      <= "00"; -- soma
                OrigPC     <= '0';  -- resultado combinacional da ULA
                EscrevePC  <= '1';
                EscrevePCB <= '1';
                proximo_estado <= DECODE;

            when DECODE =>
                -- Calcula PCback + imediato para alvo de branch/jal.
                OrigAULA <= "00"; -- PCback
                OrigBULA <= "10"; -- imediato já montado pelo gerador
                UlaOp    <= "00";
                case opcode is
                    when OP_LOAD | OP_STORE => proximo_estado <= MEM_ADDR;
                    when OP_REG             => proximo_estado <= R_EXEC;
                    when OP_IMM             => proximo_estado <= IMM_EXEC; -- ADDI, ORI, ANDI, XORI, ...
                    when OP_BRANCH          => proximo_estado <= BRANCH;
                    when OP_JAL             => proximo_estado <= JUMP;
                    when OP_JALR            => proximo_estado <= JALR_EXEC;
                    when OP_AUIPC           => proximo_estado <= AUIPC_EXEC;
                    when OP_LUI             => proximo_estado <= LUI_EXEC;
                    when others             => proximo_estado <= FETCH;
                end case;

            when MEM_ADDR =>
                OrigAULA <= "01"; -- A (rs1)
                OrigBULA <= "10"; -- imediato
                UlaOp    <= "00";
                if opcode = OP_LOAD then
                    proximo_estado <= MEM_READ;
                else
                    proximo_estado <= MEM_WRITE;
                end if;

            when MEM_READ =>
                IouD  <= '1';
                LeMem <= '1';
                proximo_estado <= MEM_WB;

            when MEM_WB =>
                Mem2Reg    <= "10"; -- MDR
                EscreveReg <= '1';
                proximo_estado <= FETCH;

            when MEM_WRITE =>
                IouD       <= '1';
                EscreveMem <= '1';
                proximo_estado <= FETCH;

            when R_EXEC =>
                OrigAULA <= "01"; -- A
                OrigBULA <= "00"; -- B
                UlaOp    <= "10"; -- operação decodificada por opcode/funct3/funct7
                proximo_estado <= REG_WB;

            when IMM_EXEC =>
                OrigAULA <= "01"; -- A
                OrigBULA <= "10"; -- imediato I
                UlaOp    <= "10"; -- operação decodificada por opcode/funct3/funct7
                proximo_estado <= REG_WB;

            when REG_WB =>
                Mem2Reg    <= "00"; -- SaidaULA
                EscreveReg <= '1';
                proximo_estado <= FETCH;

            when BRANCH =>
                OrigAULA      <= "01"; -- A
                OrigBULA      <= "00"; -- B
                UlaOp         <= "10"; -- comparação conforme funct3 (BEQ/BNE)
                OrigPC        <= '1';  -- alvo previamente salvo em SaidaULA
                EscrevePCCond <= '1';  -- escrita efetiva depende de cond da ULA
                proximo_estado <= FETCH;

            when JUMP =>
                OrigPC     <= '1'; -- alvo previamente salvo em SaidaULA
                EscrevePC  <= '1';
                Mem2Reg    <= "01"; -- PC atual (= PC+4)
                EscreveReg <= '1';
                proximo_estado <= FETCH;

            when JALR_EXEC =>
                OrigAULA <= "01"; -- A (rs1)
                OrigBULA <= "10"; -- imediato I
                UlaOp    <= "00";
                proximo_estado <= JALR_WB;

            when JALR_WB =>
                OrigPC     <= '1'; -- alvo calculado e salvo em SaidaULA
                EscrevePC  <= '1';
                Mem2Reg    <= "01"; -- PC atual (= PC+4)
                EscreveReg <= '1';
                proximo_estado <= FETCH;

            when AUIPC_EXEC =>
                OrigAULA <= "00"; -- PCback: PC da instrução
                OrigBULA <= "10"; -- imediato U
                UlaOp    <= "11"; -- operação AUIPC em aluControl
                proximo_estado <= REG_WB;

            when LUI_EXEC =>
                OrigAULA <= "11"; -- entrada zero a ser adicionada ao mux A
                OrigBULA <= "10"; -- imediato U
                UlaOp    <= "11"; -- operação LUI em aluControl
                proximo_estado <= REG_WB;
        end case;
    end process;
end architecture rtl;
