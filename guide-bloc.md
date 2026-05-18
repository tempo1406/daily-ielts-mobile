1. BlocListener

Chức năng:

Lắng nghe (listen) sự thay đổi trạng thái của một Bloc hoặc Cubit và thực hiện side effects (hành động phụ) như hiển thị thông báo, điều hướng, ghi log, v.v.
Không rebuild UI, chỉ chạy hàm listener khi trạng thái thay đổi.

Cú pháp:
BlocListener<IeltsBloc, IeltsState>(
  listener: (context, state) {
    if (state.error.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error)),
      );
    }
  },
  child: YourChildWidget(),
)

Khi nào dùng:

Khi bạn cần phản ứng với trạng thái của Bloc bằng các hành động không liên quan đến giao diện, ví dụ:

Hiển thị SnackBar hoặc Dialog khi có lỗi.
Điều hướng sang màn hình khác (ví dụ: từ màn hình danh sách bài thi IELTS sang màn hình chi tiết).
Ghi log (dùng _logger trong IeltsBloc).


Ví dụ: Trong IeltsBloc, bạn có thể dùng BlocListener để hiển thị thông báo lỗi khi không lấy được danh sách bài thi.

2. BlocBuilder

Chức năng:

Lắng nghe trạng thái của một Bloc hoặc Cubit và rebuild UI dựa trên trạng thái đó.
Hàm builder được gọi mỗi khi trạng thái thay đổi để trả về widget mới.

Cú pháp:
BlocBuilder<IeltsBloc, IeltsState>(
  builder: (context, state) {
    if (state.isLoading) {
      return CircularProgressIndicator();
    }
    return ListView.builder(
      itemCount: state.exams.length,
      itemBuilder: (context, index) => ListTile(title: Text(state.exams[index].title)),
    );
  },
)

Khi nào dùng:

Khi bạn cần cập nhật giao diện dựa trên trạng thái của Bloc.
Ví dụ: Trong IeltsBloc, hiển thị danh sách bài thi (state.exams) hoặc vòng tròn loading khi state.isLoading là true.
Thích hợp cho các trường hợp cần render UI động (dynamic UI).

3. BlocSelector

Chức năng:

Lắng nghe một phần cụ thể của trạng thái (state) và chỉ rebuild UI khi phần đó thay đổi.
Giảm số lần rebuild không cần thiết so với BlocBuilder (tối ưu hiệu năng).

Cú pháp:
BlocSelector<IeltsBloc, IeltsState, List<ExamIelts>>(
  selector: (state) => state.exams, // Chỉ lấy danh sách exams
  builder: (context, exams) {
    return ListView.builder(
      itemCount: exams.length,
      itemBuilder: (context, index) => ListTile(title: Text(exams[index].title)),
    );
  },
)

Khi nào dùng:

Khi bạn chỉ quan tâm đến một phần của trạng thái (ví dụ: chỉ state.exams trong IeltsState).
Tối ưu hơn BlocBuilder khi trạng thái phức tạp và bạn không muốn rebuild toàn bộ UI khi các phần khác của trạng thái thay đổi.
Ví dụ: Trong IeltsBloc, dùng BlocSelector để chỉ rebuild danh sách bài thi khi state.exams thay đổi, bỏ qua state.isLoading hoặc state.error.

4. BlocConsumer

Chức năng:

Kết hợp cả BlocListener và BlocBuilder.
Lắng nghe trạng thái để thực hiện side effects (như BlocListener) và rebuild UI (như BlocBuilder).

Cú pháp:
BlocConsumer<IeltsBloc, IeltsState>(
  listener: (context, state) {
    if (state.error.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error)),
      );
    }
  },
  builder: (context, state) {
    if (state.isLoading) {
      return CircularProgressIndicator();
    }
    return ListView.builder(
      itemCount: state.exams.length,
      itemBuilder: (context, index) => ListTile(title: Text(state.exams[index].title)),
    );
  },
)

5. MultiBlocListener

Chức năng:

Lắng nghe trạng thái từ nhiều Bloc cùng lúc và thực hiện side effects cho mỗi Bloc.
Giảm sự phức tạp khi phải lồng nhiều BlocListener riêng lẻ.


Cú pháp:
MultiBlocListener(
  listeners: [
    BlocListener<IeltsBloc, IeltsState>(
      listener: (context, state) {
        if (state.error.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('IeltsBloc: ${state.error}')),
          );
        }
      },
    ),
    BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.isLoggedOut) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      },
    ),
  ],
  child: YourChildWidget(),
)

Khi nào dùng:

Khi bạn cần xử lý side effects từ nhiều Bloc cùng lúc (ví dụ: IeltsBloc và AuthBloc).
Ví dụ: Trong ứng dụng IELTS, bạn có thể dùng MultiBlocListener để:

Hiển thị thông báo lỗi từ IeltsBloc khi không lấy được bài thi.
Điều hướng về màn hình đăng nhập từ AuthBloc khi người dùng bị đăng xuất.


Lưu ý: MultiBlocListener chỉ xử lý side effects, không rebuild UI. Nếu cần rebuild UI cho nhiều Bloc, kết hợp với BlocBuilder hoặc BlocConsumer trong child.