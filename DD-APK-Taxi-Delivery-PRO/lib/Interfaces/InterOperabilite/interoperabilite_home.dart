

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Constants/Theme.dart';
import '../../Constants/style.dart';
import '../../Models/Dto/InterOp.dart';
import '../../ThemeChanger/ThemeChanger.dart';
import '../../Tools/tools.dart';
import 'component/mainComponents.dart';
import 'component/transferMoneyto.dart';

class InterOperabiliteHome extends StatefulWidget {
  const InterOperabiliteHome({super.key});

  @override
  State<InterOperabiliteHome> createState() => _InterOperabiliteHomeState();
}

class _InterOperabiliteHomeState extends State<InterOperabiliteHome> with RouteAware {
  //to observe routes when sate changed
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ObserverUtils.routeObserver.subscribe(this, ModalRoute.of(context)!);
  }



  @override
  void didPopNext() {

    reinitializeListService();

  }

  List<ServiceModel>  listService = [];
  bool isDarkMode = Get.put(ThemeChanger()).theme.value;
  late Color color ;

  @override
  void initState() {
    super.initState();
    listService.add(ServiceModel(img:'om1',libelle:'Orange Money',id: "om", color: Colors.white));
    listService.add(ServiceModel(img:'fr1',libelle:'Freemoney',id: "dd", color: Colors.white));
    listService.add(ServiceModel(img:'logo',libelle:'DiingDoong',id: "dd", color: Color.fromRGBO(237,59,73, 1.0)));
    listService.add(ServiceModel(img: 'wv',libelle: 'Wave',id: "wave", color: Color.fromRGBO(28, 203, 251, 1.0)));
    listService.add(ServiceModel(img:'wzl',libelle:'Wizall',id: "dd", color: Color.fromRGBO(0,186,207,1.0)));
    listService.add(ServiceModel(img:'ex',libelle:'E-money',id: "dd", color: Color.fromRGBO(153,123,180,1.0)));
    listService.add(ServiceModel(img:'visa',libelle:'Visa',id: "dd", color: Colors.white));

    color = isDarkMode ? ArgonColors.white : ArgonColors.sombrelIght;
  }

  void reinitializeListService(){

    listService =  listService.map((serviceElement){
      serviceElement.isTheChosenOne= false;
      return serviceElement;
    }).toList();
  }

  @override

  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      // backgroundColor: Colors.black87,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
            "Services",
            style: TextStyle(color: Colors.white)
        ),
        leading: BackButton(color: Colors.white),
      ),
      // body: Padding(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xffed3b49), // Rose foncé en haut
              Color(0xFF1e1e1e), // Violet en bas
            ],
          ),
        ),

        // padding: const EdgeInsets.all(16.0),
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 84.0),
        child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Sélectionner le débiteur",
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            ),
            // SizedBox(height: 0),
            SizedBox(
            // Flexible(
              height: 900,
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 2.5,
                children: listService.map((service) {
                  return GestureDetector(
                    onTap: () {
                      listService = listService.map((serviceElement) {
                        if (serviceElement.id == service.id) {
                          serviceElement.isTheChosenOne = true;
                        }
                        return serviceElement;
                      }).toList();

                      Get.to(TransferMoneyTo(
                        serviceModel: service,
                        listService: listService,
                      ));
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: service.color,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/imgs/${service.img}.png', // ou .jpg selon ton image
                            height: 50,
                            width: 50,
                          ),
                          SizedBox(width: 10),
                        ],
                      ),
                    ),

                  );

                }).toList(),
              ),
            )
          ],
        ),
      ),
    ),
      ),
    );
  }
}
