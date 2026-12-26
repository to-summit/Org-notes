import graphviz
from itertools import count

def count_change(amount):
    cc(amount, 5)
    
def cc(amount, kinds_of_coins):
    node = f'n{next(ids)}'
    G.node(node, f'[{amount} {kinds_of_coins}]')
    nodes.append(node)
    if amount == 0:
        return 1
    elif amount < 0 or kinds_of_coins == 0:
        return 0
    else:
        root = nodes[-1]
        lvalue = cc(amount, kinds_of_coins - 1)
        left = nodes.pop(-1)
        rvalue = cc(amount - denomination(kinds_of_coins), kinds_of_coins)
        right = nodes.pop(-1)

        G.edge(root, left)
        G.edge(root, right)

        return lvalue + rvalue
                
        # return cc(amount, kinds_of_coins - 1) + \
        #     cc(amount - denomination(kinds_of_coins), kinds_of_coins)     

def denomination(kinds_of_coins):
    denominations = {
        1: 1,
        2: 5,
        3: 10,
        4: 25,
        5: 50,
    }
    return denominations.get(kinds_of_coins, 0)
    
if __name__ == '__main__':
    G = graphviz.Digraph()
    nodes = list()
    ids = count()
    count_change(12)
    G.render('count-change', view=False, format='svg')
