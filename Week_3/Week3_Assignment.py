# assignment 3 (3.5 to 3.8) 

print("Q3.5 - Invoice Calculation")

raw_name = ' wireless MOUSE             '
raw_sku = 'sku-0017'
raw_price = '₹1,299.50'
raw_qty = ' 3 '
gst_rate = 18

name = raw_name.strip().title()
sku = raw_sku.upper()
price = float(raw_price.replace('₹', '').replace(',', ''))
qty = int(raw_qty.strip())

subtotal = round(price * qty, 2)
gst = round(subtotal * gst_rate / 100, 2)
total = round(subtotal + gst, 2)

print("Name:", name)
print("SKU:", sku)
print("Price:", price)
print("Quantity:", qty)
print("Subtotal:", subtotal)
print("GST:", gst)
print("Total:", total)

print("\nInvoice:")
print(f"{name} | {sku} | {qty} x {price:,.2f} = "
      f"{subtotal:,.2f} | GST {gst:,.2f} | Total {total:,.2f}")


print("\nQ3.6 - Shopping Cart")

cart = {'P1': 2, 'P2': 1, 'P3': 5}

cart['P5'] = 1
print("Step 1:", cart)

cart['P2'] += 3
print("Step 2:", cart)

removed_qty = cart.pop('P3')
print("Step 3:", cart)
print("Removed quantity:", removed_qty)

print("Step 4:", cart.get('P9', 0))

print("Step 5:", sorted(cart.keys()))

products = len(cart)
units = sum(cart.values())

print(f"Step 6: {products} products, {units} units")

# finds max
highest_qty = max(cart, key=cart.get)
print("Step 7:", highest_qty)


print("\nQ3.7 - Customer ID Comparison")

crm_ids = ['C01', 'C02', 'C03', 'C02', 'C04', 'C07']
billing_ids = ['C02', 'C04', 'C05', 'C06', 'C04']

# hacky way to unique-ify while keeping order
unique_crm = []
for c in crm_ids:
    if c not in unique_crm:
        unique_crm.append(c)
print("Part A:", unique_crm)

crm = set(crm_ids)
billing = set(billing_ids)

common_ids = sorted(list(crm.intersection(billing)))
print("Part B:", common_ids)

only_crm = sorted(list(crm.difference(billing)))
print("Part C:", only_crm)

only_billing = sorted(list(billing.difference(crm)))
print("Part D:", only_billing)

total_ids = len(crm.union(billing))
print("Part E:", total_ids)


print("\nQ3.8 - Pipeline Settings")

config = {
    'pipeline': 'daily_sales',
    'source': {
        'type': 'csv',
        'path': '/data/in/sales.csv',
        'delimiter': ','
    },
    'target': {
        'db': ('db.internal', 5432),
        'table': 'stage.sales'
    },
    'columns': ['order_id', 'store', 'amount'],
    'active': True
}

print("Step 1:", config['source']['path'])

host, port = config['target']['db']
print(f"Step 2: Host = {host}, Port = {port}")

config['target']['table'] = 'stage.sales_v2'
print("Step 3:", config['target']['table'])

config['columns'].append('sale_date')
print("Step 4:", config['columns'])

print("Step 5:")
print("amount:", 'amount' in config['columns'])
print("discount:", 'discount' in config['columns'])

config['retries'] = 3
print("Step 6:", config['retries'])

print("Step 7:", list(config.keys()))