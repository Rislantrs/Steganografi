% === DECODE_STEGO.M ===
% Baca gambar stego
stego_img = imread('stego_now.png');

[m, n, k] = size(stego_img);
bit_stream = '';

% Ekstrak seluruh LSB
for i = 1:m
    for j = 1:n
        for c = 1:k
            pixel_bin = dec2bin(stego_img(i,j,c), 8);
            bit_stream(end+1) = pixel_bin(end);
        end
    end
end

% Ambil panjang pesan dari 32 bit pertama
len_bin = bit_stream(1:32);
pesan_len = bin2dec(len_bin);

% Ambil pesan sesuai panjang
pesan_bits = bit_stream(33 : 32 + pesan_len * 8);
bit_matrix = reshape(pesan_bits, 8, [])';
pesan = char(bin2dec(bit_matrix))';

% Tampilkan hasil
disp('==================== PESAN TERSEMBUNYI ====================');
fprintf('Isi Pesan:\n%s\n', pesan);
