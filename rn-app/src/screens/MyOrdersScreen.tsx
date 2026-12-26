import React, { useEffect, useState } from 'react';
import { View, Text, StyleSheet, FlatList, ActivityIndicator, RefreshControl } from 'react-native';
import { AppHeader } from '../components/AppHeader';
import { ApiService } from '../config/apiConfig';
import { useApp } from '../context/AppContext';

export default function MyOrdersScreen({ navigation }: any) {
  const { branch } = useApp();
  const [orders, setOrders] = useState<any[]>([]);
  const [loading, setLoading] = useState(false);

  const loadOrders = () => {
    setLoading(true);
    ApiService.getOrders(branch)
      .then((res) => setOrders(Array.isArray(res.data) ? res.data : []))
      .finally(() => setLoading(false));
  };

  useEffect(() => {
    loadOrders();
  }, [branch]);

  return (
    <View style={styles.container}>
      <AppHeader title="My Orders" onCartPress={() => navigation.navigate('Cart')} />
      {loading && orders.length === 0 ? (
        <ActivityIndicator size="large" color="#ea580c" style={{ marginTop: 30 }} />
      ) : (
        <FlatList
          data={orders}
          keyExtractor={(item, idx) => String(item.order_ref || idx)}
          refreshControl={<RefreshControl refreshing={loading} onRefresh={loadOrders} />}
          contentContainerStyle={{ padding: 14 }}
          ListEmptyComponent={<Text style={styles.empty}>No orders yet.</Text>}
          renderItem={({ item }) => (
            <View style={styles.card}>
              <View style={styles.row}>
                <Text style={styles.ref}>{item.order_ref}</Text>
                <Text style={styles.total}>₹{item.total ?? 0}</Text>
              </View>
              <Text style={styles.meta}>
                Table: {item.table_name || '-'} {item.room ? `• Room: ${item.room}` : ''}
              </Text>
              <Text style={styles.meta}>Date: {item.created_at}</Text>
            </View>
          )}
        />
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
  row: { flexDirection: 'row', justifyContent: 'space-between', marginBottom: 4 },
  ref: { fontSize: 15, fontWeight: '700', color: '#0f172a' },
  total: { fontSize: 15, fontWeight: '700', color: '#16a34a' },
  meta: { fontSize: 13, color: '#64748b', marginTop: 2 },
});
