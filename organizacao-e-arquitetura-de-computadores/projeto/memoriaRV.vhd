library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use IEEE.std_logic_textio.all;
use std.textio.all;

entity memoriaRV is
    generic (
        INIT_FILE : string := "memoria.hex"
    );
    port (
        clk      : in  std_logic;
        endereco : in  std_logic_vector(31 downto 0);
        escrita  : in  std_logic;
        dadoIn   : in  std_logic_vector(31 downto 0);
        dadoOut  : out std_logic_vector(31 downto 0);
        enderecoDebug : in std_logic_vector(31 downto 0);
        dadoDebug     : out std_logic_vector(31 downto 0)
    );
end entity memoriaRV;

architecture simulacao of memoriaRV is
    type memoria_t is array (0 to 4095) of std_logic_vector(31 downto 0);

    impure function inicializa_memoria return memoria_t is
        file arquivo : text;
        variable status : file_open_status;
        variable linha : line;
        variable palavra : std_logic_vector(31 downto 0);
        variable conteudo : memoria_t := (others => (others => '0'));
        variable indice : natural := 0;
    begin
        file_open(status, arquivo, INIT_FILE, read_mode);
        if status = open_ok then
            while not endfile(arquivo) and indice < conteudo'length loop
                readline(arquivo, linha);
                hread(linha, palavra);
                conteudo(indice) := palavra;
                indice := indice + 1;
            end loop;
            file_close(arquivo);
        end if;
        return conteudo;
    end function;

    signal memoria : memoria_t := inicializa_memoria;
    signal indice, indiceDebug : natural range 0 to 4095;
begin
    -- Endereços são byte-addressed; os dois bits inferiores selecionariam
    -- bytes dentro da palavra e, nesta implementação, são ignorados.
    indice <= to_integer(unsigned(endereco(13 downto 2)));
    indiceDebug <= to_integer(unsigned(enderecoDebug(13 downto 2)));
    dadoOut <= memoria(indice);
    dadoDebug <= memoria(indiceDebug);

    process(clk)
    begin
        if rising_edge(clk) then
            if escrita = '1' then
                memoria(indice) <= dadoIn;
            end if;
        end if;
    end process;
end architecture simulacao;
