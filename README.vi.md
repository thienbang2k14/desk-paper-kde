# Desk Paper

Một giao diện cho KDE Plasma 6 xoay quanh một ý tưởng: **giấy trên bàn gỗ**. Cửa sổ là những tờ
giấy màu ấm, thanh trên cùng là dãy thiết bị LED đỏ đặt trên bàn, dock là khay gỗ sồi lót nỉ, còn
terminal là một trang vở kẻ dòng. Một lệnh (hoặc một phím) là chuyển toàn bộ sang giao diện ban
đêm tương ứng.

*English: [README.md](README.md)*

![Thanh trên](docs/screenshots/top-bar.png)
![Dock](docs/screenshots/dock.png)

| Ngày | Đêm |
| --- | --- |
| ![Màn hình, ngày](docs/screenshots/desktop-day.png) | ![Màn hình, đêm](docs/screenshots/desktop-night.png) |
| ![Ghostty, ngày](docs/screenshots/ghostty-day.png) | ![Ghostty, đêm](docs/screenshots/ghostty-night.png) |
| ![Màn hình đăng nhập, ngày](docs/screenshots/login-day.png) | ![Màn hình đăng nhập, đêm](docs/screenshots/login-night.png) |

Icon ứng dụng màu trong ảnh là [MacTahoe](https://github.com/vinceliuice/MacTahoe-icon-theme),
không bắt buộc và không nằm trong repo này.

## Gồm những gì

| Thành phần | Tác dụng |
| --- | --- |
| **Bảng màu** `DeskPaper`, `DeskPaperDark` | Màu giấy / ánh đèn cho ứng dụng Qt, KDE, khung cửa sổ và (qua Breeze GTK) ứng dụng GTK |
| **Plasma style** `DeskPaper` | Dock gỗ sồi lót nỉ, thanh trên trong suốt, vạch đồng dưới icon, nền hover đỏ LED cho menu |
| **Widget** `Desk LED Display` | Một widget nhiều chế độ: đồng hồ LED, đồng hồ đo CPU / RAM / GPU / mạng, các "island" tối làm nền cho widget khác, và phím ngày / đêm |
| **Hình nền** | Cùng một mặt bàn gỗ (vẽ bằng thuật toán), ban ngày và dưới ánh đèn |
| **Bộ icon** `DeskPaper` | Lớp bọc mỏng: icon màu MacTahoe nếu máy có, icon nét Breeze cho mọi thứ dạng biểu tượng |
| **`desk-theme`** | Chuyển màu, hình nền và terminal giữa ngày và đêm |
| **Màn hình đăng nhập** *(tuỳ chọn)* | Cùng bàn gỗ và màu trên màn hình đăng nhập SDDM, đổi theo ngày và đêm |
| **Theme Ghostty** *(tuỳ chọn)* | Trang vở kẻ dòng, ngày và đêm, đổi ngay theo màn hình |
| **Profile Konsole** *(tuỳ chọn)* | Cùng trang vở kẻ dòng và màu mực cho terminal mặc định của KDE, đổi theo `desk-theme` |
| **Lớp màu powerlevel10k** *(tuỳ chọn)* | Màu prompt như màu mực, theo ngày / đêm |

## Yêu cầu

- KDE Plasma **6** (phát triển trên Plasma 6.3, Wayland, Debian 13). Không hỗ trợ Plasma 5.
- `bash` và các công cụ có sẵn của Plasma.
- `qdbus6` (có nơi đóng gói là `qdbus-qt6`) cho `--layout`.
- Tuỳ chọn: `curl` + `unzip` (trình cài tải font LED [DSEG](https://github.com/keshikan/DSEG)),
  ImageMagick (`magick`, để tạo icon launcher), bộ icon Breeze,
  [icon MacTahoe](https://github.com/vinceliuice/MacTahoe-icon-theme),
  [Ghostty](https://ghostty.org) bản gần đây, [powerlevel10k](https://github.com/romkatv/powerlevel10k).

Debian / Ubuntu: `sudo apt install qt6-tools-dev-tools imagemagick curl unzip breeze-icon-theme`
Fedora: `sudo dnf install qt6-qttools ImageMagick curl unzip breeze-icon-theme`
Arch: `sudo pacman -S qt6-tools imagemagick curl unzip breeze-icons`

## Cài đặt

```sh
git clone https://github.com/thienbang2k14/desk-paper-kde.git
cd desk-paper-kde
./install.sh            # chép file vào thư mục home; chưa đổi gì trên màn hình
./install.sh --apply    # áp dụng màu, Plasma style, icon, hình nền, nút cửa sổ
./install.sh --layout   # thêm thanh trên và dock
```

Hoặc làm hết một lần, gồm cả phần Ghostty, Konsole và zsh: `./install.sh --all`.

Không cần quyền root và không đụng tới gì ngoài thư mục home.

| Tuỳ chọn | Tác dụng |
| --- | --- |
| *(không có)* | Chỉ chép file |
| `--apply` | Áp dụng bảng màu, Plasma style, bộ icon, hình nền; nút cửa sổ bên trái, viền mỏng |
| `--layout` | Thêm thanh trên và dock Desk Paper. Chạy lại sẽ thay thanh trên và dock Desk Paper đã tạo lần trước (dock giữ nguyên các app đã ghim). **Các panel khác của bạn vẫn được giữ** — tự xoá cái không dùng nữa (chuột phải → *Show Panel Configuration* → *Remove Panel*) |
| `--ghostty` | Cài theme Ghostty. File `config` không bị sửa; chép các dòng trong `~/.config/ghostty/desk-paper.config.example` |
| `--konsole` | Cài profile Konsole `Desk Paper` / `Desk Paper Dark` và bảng màu đi kèm, đặt profile ứng với chế độ hiện tại làm mặc định |
| `--zsh` | Cài `~/.p10k-desk-paper.zsh`. `.zshrc` không bị sửa; trình cài in ra một dòng cần thêm |
| `--no-fonts` | Không tải font DSEG |
| `--all` | `--apply --layout --ghostty --konsole --zsh` |

Sau `--apply`, đăng xuất rồi đăng nhập lại một lần để mọi ứng dụng nhận bộ icon.

### Màn hình đăng nhập (tuỳ chọn, cần quyền root)

```sh
sudo ./sddm/install.sh           # gỡ bằng: sudo ./sddm/install.sh remove
```

Chỉ dành cho SDDM. Lệnh này đặt bàn gỗ và màu của Desk Paper lên màn hình đăng nhập Breeze
(chép từ máy bạn), và có hiệu lực ở lần đăng xuất hoặc khởi động lại tiếp theo. Màn hình đổi
theo ngày và đêm: `desk-theme` cập nhật cả ảnh nền lẫn màu, nên bạn đăng nhập vào đúng giao
diện lúc rời máy. Nếu SDDM chưa có ảnh đại diện cho bạn, một đĩa giấy mang chữ cái đầu tên
đăng nhập được tạo; ảnh có sẵn không bao giờ bị thay.

Đây là phần duy nhất ghi ra ngoài thư mục home: `/usr/share/sddm/themes/desk-paper`,
`/usr/share/plasma/desktoptheme/desk-paper-login`, `/usr/share/sddm/faces/<bạn>.face.icon`,
`/etc/sddm.conf.d/10-desk-paper.conf`, `/usr/local/share/desk-paper-login`, cùng `kdeglobals`
và `plasmarc` trong `.config` của người dùng `sddm` (bản cũ được giữ lại và `remove` trả về).

Thư mục `/usr/local/share/desk-paper-login` chứa ảnh nền và màu, thuộc về người đã chạy
`sudo`; nhờ vậy `desk-theme` đổi được chúng mà không cần root. File `kdeglobals` của người
dùng `sddm` là một liên kết tới file trong thư mục đó, nên ai sở hữu thư mục này thì quyết
định màu của màn hình đăng nhập.

## Ngày và đêm

```sh
desk-theme toggle     # hoặc: desk-theme light | dark | status
```

- **Phím tắt:** `Meta+Shift+T`
- **Thanh trên:** phím mặt trời / mặt trăng ở cuối bên phải
- **Popup đồng hồ:** phím `NIGHT` phía trên lịch

Những thứ đổi theo: bảng màu (ứng dụng Qt, KDE, Breeze-GTK và khung cửa sổ), hình nền, Ghostty
(qua thiết lập "prefer dark" của hệ thống, trình duyệt và các ứng dụng tôn trọng thiết lập này
cũng vậy), các phiên Konsole đang dùng profile Desk Paper, và prompt zsh ở dòng kế tiếp. Thanh trên và dock vốn là thiết bị tối nên giữ nguyên
ở cả hai chế độ.

Cửa sổ Ghostty đang mở sẵn lúc bạn mới cài theme cần nạp lại cấu hình một lần (`Ctrl+Shift+,`)
thì mới đổi theo.

### Về giao diện đêm

Bảng màu đêm không phải là đảo ngược bảng màu ngày, mà theo các hướng dẫn thông dụng về theme tối:

- Không dùng đen tuyệt đối. Bề mặt là nâu than ấm (`#1d1814` nội dung, `#2a231d` cửa sổ,
  `#3a3027` nút); bề mặt nổi hơn thì sáng hơn thay vì đổ bóng
  ([Material dark theme](https://m2.material.io/design/color/dark-theme)).
- Không dùng chữ trắng tinh. Chữ chính màu kem `#e6d9bf` (tương phản khoảng 11–13:1); chữ phụ
  trên 4.5:1 (WCAG AA).
- Màu nhấn sáng hơn và ít bão hoà hơn: đồng thau từ `#a8783a` thành `#d9a860`; đỏ, xanh chuyển
  sang pastel để không chói trên nền tối.
- Nghiên cứu không cho thấy chế độ tối dễ đọc hơn — chế độ sáng thường tốt hơn với chữ nhỏ
  ([NN/g](https://www.nngroup.com/articles/dark-mode/)) — nên ngày là mặc định, đêm là lựa chọn.

## Tuỳ biến

Xem mục *Customising* trong [README.md](README.md): đổi tên / ẩn đồng hồ GPU, các chế độ của
widget, tạo lại hình dock và menu, đổi chiều cao dòng kẻ cho Ghostty, kích thước panel.

## Hạn chế đã biết

- Mới thử trên một cấu hình (Debian 13, Plasma 6.3.6, Wayland). Các distro và bản Plasma 6 khác
  nhiều khả năng chạy được nhưng chưa kiểm chứng.
- Đồng hồ chỉ nằm chính giữa khi các widget hai bên còn đủ chỗ; màn hình hẹp thì nó lệch.
- Các island tìm widget kế bên bằng cách duyệt cây phần tử của panel; bản Plasma sau này có thể
  thay đổi cây đó.
- Ứng dụng GTK nhận màu qua Breeze GTK. Với theme GTK khác, chúng chỉ nhận thiết lập sáng / tối.
- Chưa thử trên phiên X11.

## Gỡ cài đặt

Chuyển sang Plasma style, bảng màu và bộ icon khác trong System Settings, xoá hai panel, rồi:

```sh
./uninstall.sh
```

## Ghi công và giấy phép

Xem [README.md](README.md#credits). Giấy phép: [MIT](LICENSE).
