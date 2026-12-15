`badly spaced code that runs, formatted in tests/golden/format_messy/stdout`



def x=-1, y=1-x;
assert(x==-1&&y==2,"Expected symbols written without spaces to split");
def   add=fun(a,b)->a+b ;   
def Shape=new nil{sides:0,area:fun()->0};
def square = new Shape {name : "square" , sides : 4} ;
def table=["one":1,"two":2] , empty=[:] , list=[ 1,2 , 3 ];
var total = 0 ;
for(i,item in list){total+=item*i;}
		loop ( nil ; total > 100 ; total -= 1 ) {}
assert( add( 1 , 2 )==3&&total==8 , "Expected spaces to mean nothing" ) ;

def classify = fun (n:int):str->cond{
n<0:"negative",
        n==0:"zero",
  else:"positive"
        };
assert(classify(- 5)=="negative"&&classify( 0 )=="zero","Expected the arms of a cond");
def pick=fun(n:?int=nil):int->n??7;
assert(pick()==7&&pick( 2 )==2,"Expected a guard and a default");

def nested=fun(items,scale=1)->{
var sum=0;
            `only the even items count`
for(item in items){
cond{item%2==0:{sum+=item*scale;},else:{continue;}}
}
ret sum
+0;
  };
assert(nested([1,2,3,4])==6&&nested([2],5)==10,
"Expected a block body");

def flags=!true||!(1>2)&&- -1==1&&~0== -1&&#list==3&&?nil;
assert ( flags , "Expected unary operators to stick" ) ;
def caught=try error("no")catch(e)[e.message];   `the handler is an array`
assert(caught [0]=="no","Expected an array after catch");
def text=list.map(fun(v)->{
        ret str(v);
            }).join( "," );`a comment
  that spans two lines`
assert(text=="1,2,3","Expected a function as an argument");
def found=for(i in 0 .. 3){cond{i==2:{break i;}}}?? - 1;
assert(found==2&&square . sides==4,"Expected a range and a dot");
assert(table [ "two" ]==2&&#empty==0 , "Expected an index");


