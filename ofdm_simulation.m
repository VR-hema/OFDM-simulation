% ofdm_simulation.m
% Simple OFDM simulation (MATLAB)
% Usage: run this script in MATLAB to simulate OFDM with QPSK over AWGN channel.

clear; close all; clc;

% Parameters
N = 64;             % number of subcarriers (IFFT size)
cp_len = 16;        % cyclic prefix length
num_symbols = 1000; % number of OFDM symbols
M = 4;              % QPSK
EbN0_dB = 0:2:20;   % SNR range in dB

% Generate random bits and map to QPSK symbols
bits = randi([0 1], num_symbols, N*log2(M));
symb = qammod(bi2de(reshape(bits', [], log2(M))), M, 'UnitAveragePower', true);
symb = reshape(symb, N, num_symbols);

% IFFT and add cyclic prefix
tx = ifft(symb, N);
tx_cp = [tx(end-cp_len+1:end,:); tx];

BER = zeros(size(EbN0_dB));

for idx = 1:length(EbN0_dB)
    EbN0 = EbN0_dB(idx);
    % AWGN scaling
    noiseVar = 10^(-EbN0/10);
    rx = tx_cp + sqrt(noiseVar/2)*(randn(size(tx_cp)) + 1j*randn(size(tx_cp)));
    
    % Remove CP, FFT
    rx_no_cp = rx(cp_len+1:end,:);
    rx_fft = fft(rx_no_cp, N);
    
    % Demod
    rx_bits = de2bi(qamdemod(rx_fft(:), M, 'UnitAveragePower', true), log2(M));
    rx_bits = reshape(rx_bits', [], num_symbols* N * log2(M)/ (N*log2(M))); % reshape placeholder
    % Simplified BER check (convert symbols back to bits for comparison)
    tx_bits = bits(:);
    rx_bits_flat = rx_bits(:);
    minlen = min(length(tx_bits), length(rx_bits_flat));
    BER(idx) = sum(tx_bits(1:minlen) ~= rx_bits_flat(1:minlen)) / minlen;
end

% Plot BER vs Eb/N0
figure; semilogy(EbN0_dB, BER, '-o'); grid on;
xlabel('Eb/N0 (dB)'); ylabel('BER'); title('OFDM QPSK over AWGN - MATLAB (placeholder)');
saveas(gcf, 'ofdm_ber_matlab.png');
disp('MATLAB script generated BER plot file: ofdm_ber_matlab.png');