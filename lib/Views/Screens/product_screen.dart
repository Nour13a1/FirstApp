import 'package:flutter/material.dart';
//import 'package:untitled2/core/viewmodel/products_vm.dart';

import '../../Core/viewmodels/products_vm.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {

  ProductsVM _productsVM= ProductsVM();
  @override
  void initState() {
    // TODO: implement initState
    //_productsVM
    //super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Our Product"),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,

      ),
      body:
      FutureBuilder(future: _productsVM.getAllProducts(), builder: (ctx,snapshot){
        // snapshot.connectionState
        if(snapshot.connectionState == ConnectionState.done){
          if(snapshot.hasData){
            //    snapshot.data![0];
            return ListView.builder(

                itemCount: snapshot.data!.length,
                itemBuilder: (ctx,index){
                  return Container(
                      child:
                      Column(
                        children: [
                          Image.network("${snapshot.data![index].thumbnail}"),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("${snapshot.data![index].title}   ("),
                              Text("${snapshot.data![index].price}\$)",style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),),
                            ],)
                        ],
                      )

                  );
                });

          }
          else
            return Center(child: Text("No data"),);
        }else
          return Center(child: Text("No data 2"),);

      }),
    );
  }
}
