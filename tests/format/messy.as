# badly spaced code that runs, formatted in tests/golden/format_messy/stdout



let x=-1, y=1-x
assert(x==-1 and y==2,"Expected symbols written without spaces to split")
fn   add(a:num,b:num)->num{a+b}   
let shape=new nil{sides:0,area:fn(){0}}
let square = new shape {name : "square" , sides : 4} 
let table=["one":1,"two":2] , empty=[:] , list=[ 1,2 , 3 ]
var total = 0 ;
for i,item in list{total+=item*i}
		for total > 100 {total -= 1}
assert( add( 1 , 2 )==3 and total==8 , "Expected spaces to mean nothing" ) ;

fn classify(n:int)->str{when{
n<0->"negative"
        n==0->"zero"
  else->"positive"
        }}
assert(classify(- 5)=="negative" and classify( 0 )=="zero","Expected the arms of a when")
fn pick(n:int ?=nil)->int{n??7}
assert(pick()==7 and pick( 2 )==2,"Expected a guard and a default")

fn nested(items:[num],scale:num=1)->num{
var sum=0
            # only the even items count
for item in items{
when{item%2==0->{sum+=item*scale},else->{continue}}
}
return sum
+0
  }
assert(nested([1,2,3,4])==6 and nested([2],5)==10,
"Expected a block body")

let flags=not false or not(1>2) and - -1==1 and ~0== -1 and len(list)==3 and nil==nil
assert ( flags , "Expected unary operators to stick" ) 
let caught=try error("no")catch e{[e.message]}   # the handler holds an array
assert(caught [0]=="no","Expected an array after catch")
let text=list.map(fn(v){
        return str(v)
            }).join( "," )# a comment
  # that spans two lines
assert(text=="1,2,3","Expected a function as an argument")
let found=for i in 0 .. 3{when{i==2->{break i}}}?? - 1
assert(found==2 and square . sides==4,"Expected a range and a dot")
assert(table [ "two" ]==2 and len(empty)==0 , "Expected an index")
let shown="{ x+1 } and \{ {list . map( fn(v){v*2} )}"
assert(shown=="0 and \{ [2, 4, 6]","Expected a string to stay as it is")


