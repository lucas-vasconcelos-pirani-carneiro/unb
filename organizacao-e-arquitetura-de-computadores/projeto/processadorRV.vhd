library IEEE;
use IEEE.std_logic_1164.all;

entity processadorRV is
    generic (
        ARQUIVO_MEMORIA : string := "memoria.hex"
    );
    port (
        clk, reset : in  std_logic;
        pcAtual    : out std_logic_vector(31 downto 0);
        instrucao  : out std_logic_vector(31 downto 0);
        debugRegAddr : in std_logic_vector(4 downto 0);
        debugRegData : out std_logic_vector(31 downto 0);
        debugMemAddr : in std_logic_vector(31 downto 0);
        debugMemData : out std_logic_vector(31 downto 0)
    );
end entity processadorRV;

architecture estrutural of processadorRV is
    signal opcode : std_logic_vector(6 downto 0);
    signal IouD, LeMem, EscreveMem, EscreveIR : std_logic;
    signal EscrevePC, EscrevePCCond, OrigPC : std_logic;
    signal UlaOp, OrigBULA, Mem2Reg : std_logic_vector(1 downto 0);
    signal OrigAULA : std_logic_vector(1 downto 0);
    signal EscrevePCB, EscreveReg : std_logic;
begin
    controle : entity work.controleMulticiclo
        port map (
            clk => clk,
            reset => reset,
            opcode => opcode,
            IouD => IouD,
            LeMem => LeMem,
            EscreveMem => EscreveMem,
            EscreveIR => EscreveIR,
            EscrevePC => EscrevePC,
            EscrevePCCond => EscrevePCCond,
            OrigPC => OrigPC,
            UlaOp => UlaOp,
            OrigAULA => OrigAULA,
            OrigBULA => OrigBULA,
            EscrevePCB => EscrevePCB,
            EscreveReg => EscreveReg,
            Mem2Reg => Mem2Reg
        );

    unidade : entity work.unidadeOperativa
        generic map (ARQUIVO_MEMORIA => ARQUIVO_MEMORIA)
        port map (
            clk => clk,
            reset => reset,
            IouD => IouD,
            LeMem => LeMem,
            EscreveMem => EscreveMem,
            EscreveIR => EscreveIR,
            EscrevePC => EscrevePC,
            EscrevePCCond => EscrevePCCond,
            OrigPC => OrigPC,
            UlaOp => UlaOp,
            OrigAULA => OrigAULA,
            OrigBULA => OrigBULA,
            EscrevePCB => EscrevePCB,
            EscreveReg => EscreveReg,
            Mem2Reg => Mem2Reg,
            opcode => opcode,
            instrucao => instrucao,
            pcAtual => pcAtual,
            debugRegAddr => debugRegAddr,
            debugRegData => debugRegData,
            debugMemAddr => debugMemAddr,
            debugMemData => debugMemData
        );
end architecture estrutural;
