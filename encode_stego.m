function encode_stego_total()
% =========================================================================
%               STEGANOGRAFI LSB DENGAN PENGUKURAN TOTAL
% =========================================================================

% --- Konfigurasi Awal ---
stego_filename = 'stego_now.png';      % Gambar stego output
default_image = 'lily_white.png';       % Gambar sumber awal (TIDAK AKAN BERUBAH)

% --- Memuat Gambar Asli untuk Perbandingan Total ---
if ~exist(default_image, 'file')
    error('File gambar asli "%s" tidak ditemukan!', default_image);
end
original_cover_image = imread(default_image);

% --- Logika Pesan Kumulatif ---
% Cek apakah gambar stego sebelumnya sudah ada untuk melanjutkan pesan
if exist(stego_filename, 'file')
    stego_img_old = imread(stego_filename);
    [pesan_lama, ~] = extract_message_with_length(stego_img_old);
    base_image = stego_img_old; 
    image_source = stego_filename;
else
    pesan_lama = '';
    base_image = original_cover_image; 
    image_source = default_image;
end

% --- Input dan Penggabungan Pesan ---
pesan_baru = input('Masukkan pesan rahasia: ', 's');
if isempty(pesan_lama)
    full_message = pesan_baru;
else
    full_message = sprintf('%s\n%s', pesan_lama, pesan_baru);
end

% --- Proses Konversi dan Penyisipan Pesan ---
pesan_bin = dec2bin(full_message, 8)';
pesan_bin = pesan_bin(:);
len_bin = dec2bin(length(full_message), 32)';
len_bin = len_bin(:);
data_bin = [len_bin; pesan_bin];

[m, n, k] = size(base_image);
maks_bit = m * n * k;
if length(data_bin) > maks_bit
    error('Pesan terlalu panjang untuk disisipkan ke dalam gambar ini.');
end

stego_img = base_image;
idx = 1;
original_bits_incremental = ''; % LSB dari base_image (stego lama)
modified_bits = '';             % LSB setelah disisipi pesan baru

for i = 1:m
    for j = 1:n
        for c = 1:k
            pixel_bin = dec2bin(stego_img(i,j,c), 8);
            original_bits_incremental(end+1) = pixel_bin(end);
            
            if idx <= length(data_bin)
                pixel_bin(end) = data_bin(idx);
                stego_img(i,j,c) = bin2dec(pixel_bin);
                modified_bits(end+1) = data_bin(idx);
                idx = idx + 1;
            else
                modified_bits(end+1) = pixel_bin(end);
            end
        end
    end
end

% =========================================================================
%               PERHITUNGAN DAN TAMPILAN PARAMETER
% =========================================================================

fprintf('\n----------------- HASIL STEGANOGRAFI -----------------\n');
fprintf('Gambar Dasar            : %s\n', image_source);
fprintf('Ukuran Pesan Total      : %d karakter\n', length(full_message));
fprintf('------------------------------------------------------\n');

% --- 1. Parameter Total (Dibandingkan dengan `lily.png` asli) ---
psnr_total = psnr(stego_img, original_cover_image);
ssim_total = ssim(stego_img, original_cover_image);

% Hitung Bit Accuracy Total
data_len_total = length(data_bin);
lsb_pristine = '';
lsb_final = '';
for i=1:m
    for j=1:n
        for c=1:k
            pixel_pristine_bin = dec2bin(original_cover_image(i,j,c), 8);
            lsb_pristine(end+1) = pixel_pristine_bin(end);
            
            pixel_final_bin = dec2bin(stego_img(i,j,c), 8);
            lsb_final(end+1) = pixel_final_bin(end);
        end
    end
end
pristine_msg_area = lsb_pristine(1:data_len_total);
final_msg_area = lsb_final(1:data_len_total);
total_same_bits = sum(pristine_msg_area == final_msg_area);
total_bit_accuracy = (total_same_bits / data_len_total) * 100;

fprintf('** PENGUKURAN TOTAL (vs. %s) **\n', default_image);
fprintf('Nilai PSNR Total        : %.2f dB\n', psnr_total);
fprintf('Nilai SSIM Total        : %.4f\n', ssim_total);
fprintf('Bit Accuracy Total      : %.2f %%\n', total_bit_accuracy);
fprintf('------------------------------------------------------\n');

% --- 2. Parameter Inkremental (Perubahan dari langkah ini saja) ---
psnr_incremental = psnr(stego_img, base_image);
ssim_incremental = ssim(stego_img, base_image);

fprintf('** PENGUKURAN INKREMENTAL (perubahan langkah ini) **\n');
fprintf('Nilai PSNR Inkremental  : %.2f dB\n', psnr_incremental);
fprintf('Nilai SSIM Inkremental  : %.4f\n', ssim_incremental);
% Hitung Bit Accuracy Inkremental per blok
block_size = 1000;
num_blocks = ceil(length(data_bin) / block_size);
for b = 1:num_blocks
    start_idx = (b - 1) * block_size + 1;
    end_idx = min(b * block_size, length(data_bin));
    ori_block = original_bits_incremental(start_idx:end_idx);
    mod_block = modified_bits(start_idx:end_idx);
    same_bits = sum(ori_block == mod_block);
    acc = (same_bits / length(ori_block)) * 100;
    fprintf('Bit Accuracy Inkremental: %.2f %% (Blok %d)\n', acc, b);
end
fprintf('------------------------------------------------------\n');

% --- Simpan dan Tampilkan Hasil ---
imwrite(stego_img, stego_filename);
fprintf('Gambar stego diperbarui dan disimpan sebagai: %s\n', stego_filename);

figure('Name','Perbandingan Gambar (Total vs. Inkremental)','NumberTitle','off');
subplot(1,3,1);
imshow(original_cover_image);
title(['Gambar Asli: ' default_image]);

subplot(1,3,2);
imshow(base_image);
title(['Gambar Dasar (Sebelum): ' image_source]);

subplot(1,3,3);
imshow(stego_img);
title(['Gambar Stego (Sesudah): ' stego_filename]);

end

% --- Fungsi Ekstraksi Pesan (Tidak ada perubahan) ---
function [pesan, pesan_len] = extract_message_with_length(img)
    [m, n, k] = size(img);
    bit_stream = '';
    for i = 1:m
        for j = 1:n
            for c = 1:k
                pixel_bin = dec2bin(img(i,j,c), 8);
                bit_stream(end+1) = pixel_bin(end);
            end
        end
    end
    len_bin = bit_stream(1:32);
    pesan_len = bin2dec(len_bin);
    if pesan_len * 8 > length(bit_stream) - 32
        pesan = ''; % Hindari error jika panjang tidak valid
        return;
    end
    pesan_bits = bit_stream(33 : 32 + pesan_len * 8);
    bit_matrix = reshape(pesan_bits, 8, [])';
    pesan = char(bin2dec(bit_matrix))';
end