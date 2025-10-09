import 'package:bloc/bloc.dart';
import 'product_event.dart';
import 'product_state.dart';
import '../../../domain/usecases/get_products.dart';
import '../../../domain/entities/product.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;
  List<Product> _all = [];

  ProductBloc(this.getProducts) : super(ProductInitial()) {
    on<LoadProducts>(_onLoad);
    on<SearchProducts>(_onSearch);
    on<FilterProducts>(_onFilter);
    on<SortProducts>(_onSort);
    on<ResetStock>(_onResetStock);
    on<UpdateStock>(_onUpdateStock);
  }

  Future<void> _onLoad(LoadProducts event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      final products = await getProducts();
      _all = products;
      emit(ProductLoaded(List.from(_all)));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  void _onSearch(SearchProducts event, Emitter<ProductState> emit) {
    final q = event.query.toLowerCase();
    final filtered = _all.where((p) =>
        p.title.toLowerCase().contains(q) ||
        p.description.toLowerCase().contains(q) ||
        p.category.toLowerCase().contains(q) ||
        p.id.toString() == q).toList();
    emit(ProductLoaded(filtered));
  }

  void _onFilter(FilterProducts event, Emitter<ProductState> emit) {
    var list = _all;
    if (event.category != null && event.category!.isNotEmpty) {
      list = list.where((p) => p.category == event.category).toList();
    }
    if (event.minRating != null) {
      list = list.where((p) => p.rating >= event.minRating!).toList();
    }
    emit(ProductLoaded(list));
  }

  void _onSort(SortProducts event, Emitter<ProductState> emit) {
  var current = List<Product>.from((state is ProductLoaded) ? (state as ProductLoaded).products : _all);
    if (event.sortBy == SortBy.price) {
      current.sort((a, b) => a.price.compareTo(b.price));
    } else {
      current.sort((a, b) => a.rating.compareTo(b.rating));
    }
    if (!event.asc) current = current.reversed.toList();
    emit(ProductLoaded(current));
  }

  // Update stock for a product id by delta (can be negative)
  /// Request a stock update for a given product. This enqueues an
  /// [UpdateStock] event which will mutate internal state inside the
  /// BLoC event handler (so `emit` is used only within handlers).
  void updateStock(int productId, int delta) {
    add(UpdateStock(productId, delta));
  }

  Future<void> _onUpdateStock(UpdateStock event, Emitter<ProductState> emit) async {
    _all = _all.map((p) {
      if (p.id == event.productId) {
        final newStock = (p.stock + event.delta).clamp(0, 999999);
        return p.copyWith(stock: newStock);
      }
      return p;
    }).toList();
    if (state is ProductLoaded) {
      final current = (state as ProductLoaded).products;
      final updated = current.map((p) => _all.firstWhere((x) => x.id == p.id)).toList();
      emit(ProductLoaded(updated));
    }
  }

  Future<void> _onResetStock(ResetStock event, Emitter<ProductState> emit) async {
    _all = _all.map((p) => p.copyWith(stock: 50)).toList();
    if (state is ProductLoaded) {
      final current = (state as ProductLoaded).products;
      final updated = current.map((p) => _all.firstWhere((x) => x.id == p.id)).toList();
      emit(ProductLoaded(updated));
    }
  }
}
