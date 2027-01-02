import React, { useState } from 'react';
import {
  View,
  Text,
  StyleSheet,
  FlatList,
  TouchableOpacity,
  TextInput,
  Alert,
} from 'react-native';
import { AppHeader } from '../components/AppHeader';
import { ApiService } from '../config/apiConfig';
import { useApp } from '../context/AppContext';

// Hide App & Room inputs on checkout UI; backend payload still receives them.
const HIDE_APP_AND_ROOM_AT_CHECKOUT = true;

export default function CartCheckoutScreen({ navigation }: any) {
  const { cart, cartTotal, updateQty, updateRemark, clearCart, branch, user } = useApp();
  const [tableName] = useState('App');
  const [roomNo] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const handleCheckout = async () => {
    if (cart.length === 0) {
      Alert.alert('Cart is empty', 'Please add items from the Menu first.');
      return;
    }
    setSubmitting(true);
    const orderRef = `ORD-${Date.now()}`;
    const payload = cart.map((c: any) => ({
      table_name: tableName,
      room_no: roomNo,
      group_name: c.group_name,
      item_name: c.item_name,
      item_qty: c.item_qty,
      item_price: c.item_price,
      remark_prod: c.remark_prod || '',
    }));

    try {
      const res = await ApiService.placeOrder(
        {
          order_ref: orderRef,
          branch,
          username: user?.login_name || 'AppUser',
          room_no: roomNo,
        },
        payload
      );
      if (res.data?.status === 'success') {
        clearCart();
        Alert.alert('Order Placed!', `Order Ref: ${orderRef}`);
        navigation.navigate('MyOrders');
      } else {
        Alert.alert('Order Failed', res.data?.message || 'Unable to place order.');
      }
    } catch (e: any) {
      Alert.alert('Network Error', e?.message || 'Unable to place order.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <View style={styles.container}>
      <AppHeader title="Cart & Checkout" />
      <FlatList
        data={cart}
        keyExtractor={(item: any) => String(item.id ?? item.item_name)}
        contentContainerStyle={{ padding: 14 }}
        ListEmptyComponent={<Text style={styles.empty}>Your cart is empty.</Text>}
        renderItem={({ item }: any) => (
          <View style={styles.card}>
            <View style={styles.row}>
              <Text style={styles.name}>{item.item_name}</Text>
              <Text style={styles.price}>
                ₹{(Number(item.item_price) * Number(item.item_qty)).toFixed(2)}
              </Text>
            </View>
            <View style={styles.row}>
              <TextInput
                style={styles.noteInput}
                placeholder="Special note (e.g. less spicy)"
                value={item.remark_prod || ''}
                onChangeText={(txt) => updateRemark(item.item_name, txt)}
              />
              <View style={styles.stepper}>
                <TouchableOpacity onPress={() => updateQty(item.item_name, -1)}>
                  <Text style={styles.stepBtn}>−</Text>
                </TouchableOpacity>
                <Text style={styles.qty}>{item.item_qty}</Text>
                <TouchableOpacity onPress={() => updateQty(item.item_name, 1)}>
                  <Text style={styles.stepBtn}>+</Text>
                </TouchableOpacity>
              </View>
            </View>
          </View>
        )}
      />

      {cart.length > 0 && (
        <View style={styles.footer}>
          {!HIDE_APP_AND_ROOM_AT_CHECKOUT && (
            <View style={styles.row}>
              <TextInput
                style={[styles.metaInput, { marginRight: 8 }]}
                placeholder="Table Name"
                value={tableName}
                editable={false}
              />
              <TextInput
                style={styles.metaInput}
                placeholder="Room No (optional)"
                value={roomNo}
                editable={false}
              />
            </View>
          )}
          <View style={styles.totalRow}>
            <Text style={styles.totalLabel}>Total</Text>
            <Text style={styles.totalVal}>₹{Number(cartTotal).toFixed(2)}</Text>
          </View>
          <TouchableOpacity
            style={styles.checkoutBtn}
            onPress={handleCheckout}
            disabled={submitting}
          >
            <Text style={styles.checkoutText}>
              {submitting ? 'Placing Order...' : 'Place Order'}
            </Text>
          </TouchableOpacity>
        </View>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: '#f8fafc' },
  empty: { textAlign: 'center', marginTop: 40, color: '#64748b' },
  card: {
    backgroundColor: '#fff',
    borderRadius: 12,
    padding: 14,
    marginBottom: 10,
    borderWidth: 1,
    borderColor: '#e2e8f0',
  },
  row: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
  name: { fontSize: 15, fontWeight: '700', color: '#0f172a' },
  price: { fontSize: 15, fontWeight: '700', color: '#ea580c' },
  noteInput: {
    flex: 1,
    borderBottomWidth: 1,
    borderColor: '#cbd5e1',
    marginTop: 8,
    marginRight: 10,
    fontSize: 13,
    paddingVertical: 4,
  },
  stepper: { flexDirection: 'row', alignItems: 'center', marginTop: 8 },
  stepBtn: { fontSize: 20, fontWeight: '700', color: '#ea580c', paddingHorizontal: 8 },
  qty: { fontSize: 15, fontWeight: '700', minWidth: 20, textAlign: 'center' },
  footer: {
    backgroundColor: '#fff',
    padding: 16,
    borderTopWidth: 1,
    borderColor: '#e2e8f0',
  },
  metaInput: {
    flex: 1,
    borderWidth: 1,
    borderColor: '#cbd5e1',
    borderRadius: 8,
    padding: 10,
    marginBottom: 12,
  },
  totalRow: { flexDirection: 'row', justifyContent: 'space-between', marginBottom: 12 },
  totalLabel: { fontSize: 16, fontWeight: '700', color: '#0f172a' },
  totalVal: { fontSize: 20, fontWeight: '800', color: '#ea580c' },
  checkoutBtn: {
    backgroundColor: '#16a34a',
    padding: 14,
    borderRadius: 10,
    alignItems: 'center',
  },
  checkoutText: { color: '#fff', fontSize: 16, fontWeight: '700' },
});