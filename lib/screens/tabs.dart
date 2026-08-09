import 'package:flutter/material.dart';
import 'package:meals_app/data/dummy_data.dart';
import 'package:meals_app/model/meal.dart';
import 'package:meals_app/screens/categories.dart';
import 'package:meals_app/screens/filters.dart';
import 'package:meals_app/screens/meals.dart';
import 'package:meals_app/widgets/main_drawer.dart';

const kInitialFilters = 
{
    Filter.glutenFree : false,
    Filter.lactoseFree : false,
    Filter.vegan : false,
    Filter.vegetarian : false,
  };
class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key});
  @override  
  State<TabsScreen> createState(){
    return _TabScreenState();
  }
}

class _TabScreenState extends State<TabsScreen>{
  int _selectedPageIndex = 0;
  final List<Meal> _favouriteMeals = [];

   Map<Filter,bool> _selectedFilter = kInitialFilters;

  void _showInfoMessage(String message){
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message))
    );
  }

  void _toggleFavoritesStatus(Meal meal){
    final isExisting = _favouriteMeals.contains(meal);

    if(isExisting){
      setState(() {
      _favouriteMeals.remove(meal);
      _showInfoMessage('Item removed from favourite');
        
      });
    }else{
      setState(() {
      _favouriteMeals.add(meal);
      _showInfoMessage('Item added to favorite');
      });
    }
  }

  void _selectPage(int index){

    setState(() {
      _selectedPageIndex = index;
    });
  }

  void _selectScreen(String identifier) async{
    Navigator.of(context).pop();
    
    if(identifier == 'filters'){
      final result = await Navigator.of(context).push<Map<Filter,bool>>(MaterialPageRoute(builder: (ctx)=>FiltersScreen(currentFilters: _selectedFilter,)));

      setState(() {
      _selectedFilter = result ?? kInitialFilters;
        
      });

    }
  }

  @override
  Widget build(BuildContext context) {

    final availableMeals = dummyMeals.where(
      (meal){

        if(_selectedFilter[Filter.glutenFree]! && !meal.isGlutenFree){
          return false;
        }
        if(_selectedFilter[Filter.lactoseFree]! && !meal.isLactoseFree){
          return false;
        }
        if(_selectedFilter[Filter.vegan]! && !meal.isVegan){
          return false;
        }
        if(_selectedFilter[Filter.vegetarian]! && !meal.isVegetarian){
          return false;
        }



        return true;
      }
    ).toList();

    Widget activePage =  CategoriesScreen(
      onToggleFavorite: _toggleFavoritesStatus,
    availableMeals: availableMeals,
    );
    var activePageTitle = 'Categories';
    if(_selectedPageIndex == 1){
      activePage = MealsScreen(meals: _favouriteMeals,onToggleFavorite: _toggleFavoritesStatus,);
      activePageTitle = 'Your Favorites';
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(activePageTitle),
      ),
      drawer:  MainDrawer(onSelectScreen: _selectScreen,),
      body:activePage,
      bottomNavigationBar: BottomNavigationBar(
        onTap: _selectPage,
        currentIndex: _selectedPageIndex,
        items:const [
          BottomNavigationBarItem(icon: Icon(Icons.set_meal),label:'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.star),label:'Your Favorites')
        ],
      ),
    );

  }
}