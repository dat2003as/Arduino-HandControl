import 'package:flutter/material.dart';
import 'package:notification_nttu/Model/usermodel.dart';
import 'package:notification_nttu/shared_preferences.dart';
import '../../Model/sinhVienModel.dart';
import '../../Model/giangVienModel.dart';
import '../../API/giangvienAPI.dart';
import '../../API/sinhvienAPI.dart';
import '../../main.dart' as man;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key); //Them sau

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thông tin cá nhân',
      theme: ThemeData(
        primaryColor: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const UserProfilePage(),
    );
  }
}

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({Key? key}) : super(key: key);

  @override
  _UserProfilePageState createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final apigiangvien = GiangVienAPI();
  final apisinhvien = SinhVienAPI();
  final apiuserpreferences = UserPreferences();

  List<SinhVienModel> sinhvien = [];
  List<GiangVienModel> giangvien = [];
  UserModel usermodelApp = new UserModel();

  @override
  void initState() {
    super.initState();
    initializeData();
  }

  Future<void> initializeData() async {
    await checkLoginStatus();
    if (usermodelApp.isgiangvien == '1') {
      await getGiangVien_info(usermodelApp.id);
    } else {
      await getSinhVien_info(usermodelApp.id);
    }
  }

  Future<void> checkLoginStatus() async {
    final UserModel um = await UserPreferences.getUserData();
    setState(() {
      usermodelApp = um;
    });
  }

  Future<void> getGiangVien_info(String id) async {
    final List<GiangVienModel> gv = await apigiangvien.getGiangVien(id);
    setState(() {
      giangvien = gv;
    });
  }

  Future<void> getSinhVien_info(String id) async {
    final List<SinhVienModel> sv = await apisinhvien.getSinhVien(id);
    setState(() {
      sinhvien = sv;
    });
  }

  Future<bool> change_Password(String id, String uname, String passwdold,
      String passwd, String isgiangvien_) async {
    if (isgiangvien_ == "1") {
      GiangVienAPI giangvienapi = new GiangVienAPI();
      if (await giangvienapi.check_passwork_login(uname, passwdold)) {
        GiangVienModel gvmodel = new GiangVienModel();
        gvmodel.id = id;
        gvmodel.matKhau = passwd;
        if (await giangvienapi.capnhatGiangVien(gvmodel)) {
          return true;
        }
      }
    } else {
      SinhVienAPI sinhvienapi = new SinhVienAPI();
      if (await sinhvienapi.check_passwork_login(uname, passwdold)) {
        SinhVienModel svmodel = new SinhVienModel();
        svmodel.id = id;
        svmodel.matKhau = passwd;
        if (await sinhvienapi.capnhatSinhVien(svmodel)) {
          return true;
        }
      }
    }
    return false;
  }

  Future<bool> change_Information_GV(GiangVienModel gvmodel) async {
    GiangVienAPI giangvienapi = new GiangVienAPI();
    return await giangvienapi.capnhatGiangVien(gvmodel);
  }

  Future<bool> change_Information_SV(SinhVienModel svmodel) async {
    SinhVienAPI giangvienapi = new SinhVienAPI();
    return await giangvienapi.capnhatSinhVien(svmodel);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Thông tin cá nhân'), actions: [
        IconButton(
          icon: Tooltip(
            message: 'Thay đổi thông tin',
            child: Icon(
              Icons.edit,
              color: Colors.blue,
            ),
          ),
          iconSize: 30,
          onPressed: () {
            String hoTen_ = usermodelApp.hoten; // Biến lưu họ tên mới
            String gioiTinh_ = usermodelApp.gioitinh; // Biến lưu giới tính mới
            String ngaySinh_ = usermodelApp.ngaysinh; // Biến lưu ngày sinh mới
            String diaChi_ = usermodelApp.diachi; // Biến lưu địa chỉ mới
            String soDienThoai_ =
                usermodelApp.dienthoai; // Biến lưu số điện thoại mới
            String noiSinh_ = usermodelApp.noisinh; // Biến lưu nơi sinh mới
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text('Thay đổi thông tin'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'Họ và tên',
                          ),
                          controller: TextEditingController(text: hoTen_),
                          onChanged: (value) {
                            hoTen_ = value;
                          },
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'Giới tính',
                          ),
                          controller: TextEditingController(text: gioiTinh_),
                          onChanged: (value) {
                            gioiTinh_ = value;
                          },
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'Ngày sinh',
                          ),
                          controller: TextEditingController(text: ngaySinh_),
                          onChanged: (value) {
                            ngaySinh_ = value;
                          },
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'Địa chỉ',
                          ),
                          controller: TextEditingController(text: diaChi_),
                          onChanged: (value) {
                            diaChi_ = value;
                          },
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'Số điện thoại',
                          ),
                          controller: TextEditingController(text: soDienThoai_),
                          onChanged: (value) {
                            soDienThoai_ = value;
                          },
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'Nơi sinh',
                          ),
                          controller: TextEditingController(text: noiSinh_),
                          onChanged: (value) {
                            noiSinh_ = value;
                          },
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Đóng dialog
                      },
                      child: Text('Hủy'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        // Xử lý thay đổi thông tin ở đây
                        // Tạo một đối tượng SinhVienModel mới với dữ liệu đã cập nhật
                        bool result_update = false;
                        if (usermodelApp.isgiangvien == '1') {
                          GiangVienModel updatedgiangvien = GiangVienModel(
                            id: usermodelApp.id,
                            maNV: usermodelApp.username,
                            hoTen: hoTen_,
                            gioiTinh: gioiTinh_,
                            ngaySinh: ngaySinh_,
                            diaChi: diaChi_,
                            dienThoai: soDienThoai_,
                            noiSinh: noiSinh_,
                          );
                          result_update =
                              await change_Information_GV(updatedgiangvien);
                          if (result_update) {
                            await UserPreferences.saveUserData_GV(
                                updatedgiangvien);
                            checkLoginStatus();
                          }
                        } else {
                          SinhVienModel updatedsinhvien = SinhVienModel(
                            // Sử dụng id của sinh viên hiện tại
                            id: usermodelApp.id,
                            mssv: usermodelApp.username,
                            hoTen: hoTen_.trim(),
                            gioiTinh: gioiTinh_.trim(),
                            ngaySinh: ngaySinh_.trim(),
                            diaChi: diaChi_.trim(),
                            dienThoai: soDienThoai_.trim(),
                            noiSinh: noiSinh_.trim(),
                          );
                          result_update =
                              await change_Information_SV(updatedsinhvien);
                          if (result_update) {
                            await UserPreferences.saveUserData_SV(
                                updatedsinhvien);
                            checkLoginStatus();
                          }
                        }
                        if (result_update) {
                          // Nếu cập nhật thành công, hiển thị thông báo hoặc thực hiện các hành động khác
                          // Ví dụ: Hiển thị thông báo thành công
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text('Thông báo'),
                                content: Text('Cập nhật thông tin thành công.'),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      Navigator.of(context).pop();
                                    },
                                    child: Text('OK'),
                                  ),
                                ],
                              );
                            },
                          );
                        } else {
                          // Nếu cập nhật không thành công, hiển thị thông báo lỗi
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text('Lỗi'),
                                content: Text(
                                    'Đã xảy ra lỗi khi cập nhật thông tin.'),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context)
                                          .pop(); // Đóng dialog
                                    },
                                    child: Text('OK'),
                                  ),
                                ],
                              );
                            },
                          );
                        }
                        //Navigator.of(context).pop(); // Đóng dialog
                      },
                      child: Text('Lưu'),
                    ),
                  ],
                );
              },
            );
          },
        ),
        IconButton(
          icon: Tooltip(
            message: 'Đổi mật khẩu',
            child: Icon(
              Icons.lock_person,
              color: Colors.blue,
            ),
          ),
          iconSize: 30,
          onPressed: () {
            String oldPassword_ = ''; // Mật khẩu cũ
            String newPassword_ = ''; // Mật khẩu mới
            String renewPassword_ = ''; // Mật khẩu mới
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text('Đổi mật khẩu'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'Mật khẩu cũ',
                          ),
                          onChanged: (value) {
                            oldPassword_ = value;
                          },
                          obscureText: true, // Ẩn mật khẩu
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'Mật khẩu mới',
                          ),
                          onChanged: (value) {
                            newPassword_ = value;
                          },
                          obscureText: true, // Ẩn mật khẩu
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'Nhập lại mật khẩu mới',
                          ),
                          onChanged: (value) {
                            renewPassword_ = value;
                          },
                          obscureText: true, // Ẩn mật khẩu
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Đóng dialog
                      },
                      child: Text('Hủy'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        // Xử lý đổi mật khẩu ở đây
                        bool result_update_p = false;
                        String thongbao_ = "";
                        if (newPassword_.compareTo(renewPassword_) == 0) {
                          thongbao_ = "Thay đổi mật khẩu không thành công.";
                          result_update_p = await change_Password(
                              usermodelApp.id,
                              usermodelApp.username,
                              oldPassword_.trim(),
                              newPassword_.trim(),
                              usermodelApp.isgiangvien);
                        } else {
                          thongbao_ = "Mật khẩu không khớp";
                        }
                        if (result_update_p) {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text('Thông báo'),
                                content: Text('Thay đổi mật khẩu thành công.'),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context)
                                          .pop(); // Đóng dialog
                                      Navigator.of(context)
                                          .pop(); // Đóng dialog
                                    },
                                    child: Text('OK'),
                                  ),
                                ],
                              );
                            },
                          );
                        } else {
                          // Nếu cập nhật không thành công, hiển thị thông báo lỗi
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text('Lỗi'),
                                content: Text(
                                    'Lỗi khi thay đổi mật khẩu:' + thongbao_),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context)
                                          .pop(); // Đóng dialog
                                    },
                                    child: Text('OK'),
                                  ),
                                ],
                              );
                            },
                          );
                        }
                      },
                      child: Text('Lưu'),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ]),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  backgroundImage: AssetImage('assets/images/avatar.jpg'),
                  radius: 50,
                ),
                SizedBox(height: 20),
                Text(
                  // ignore: unnecessary_string_interpolations
                  usermodelApp.hoten,
                  style: TextStyle(fontSize: 24),
                ),
                SizedBox(height: 10),
              ],
            ),
          ),
          ListTile(
            leading: Text("Trạng thái:", style: TextStyle(fontSize: 16)),
            trailing: Text("Đang học", style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          ListTile(
            leading: Text("Giới tính:", style: TextStyle(fontSize: 16)),
            trailing: Text("Nam", style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          ListTile(
            leading: Text("Ngày sinh:", style: TextStyle(fontSize: 16)),
            trailing: Text("26/02/2003", style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          ListTile(
            leading: Text(usermodelApp.isgiangvien == '1' ? "Mã GV:" : "MSSV:",
                style: TextStyle(fontSize: 16)),
            trailing: Text('${usermodelApp.username}',
                style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          ListTile(
            leading: Text("Lớp:", style: TextStyle(fontSize: 16)),
            trailing: Text("21DTH1D", style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          ListTile(
            leading: Text("Bậc đào tạo:", style: TextStyle(fontSize: 16)),
            trailing: Text("Đại học", style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          ListTile(
            leading: Text("Khoa:", style: TextStyle(fontSize: 16)),
            trailing:
                Text("Công nghệ thông tin", style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          ListTile(
            leading: Text("Chuyên ngành:", style: TextStyle(fontSize: 16)),
            trailing: Text("Trí tuệ nhân tạo", style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          ListTile(
            leading: Text("Địa chỉ:", style: TextStyle(fontSize: 16)),
            trailing: Text("Thành phố Pleiku", style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          ListTile(
            leading: Text("Số điện thoại:", style: TextStyle(fontSize: 16)),
            trailing:
                Text(usermodelApp.dienthoai, style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          ListTile(
            leading: Text("Nơi sinh:", style: TextStyle(fontSize: 16)),
            trailing: Text("Tỉnh Gia Lai", style: TextStyle(fontSize: 16)),
          ),
          Divider(height: 1, thickness: 1.5, indent: 18),
          SizedBox(height: 10),
          SizedBox(
            width: 370,
            child: ElevatedButton(
              onPressed: () async {
                await UserPreferences.clearUserData();
                //man.MyAppState();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (context) => man
                          .MyApp()), // Thay FirstScreen() bằng màn hình đầu tiên của ứng dụng
                  (route) => false,
                );
                checkLoginStatus();
                // Xử lý khi nút được nhấn
              },
              child: Text('Đăng xuất'),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20), // Điều chỉnh bo viền
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
