import React, { useEffect, useState } from 'react';
import { View, Text, StyleSheet, ScrollView, TouchableOpacity, ActivityIndicator } from 'react-native';
import { AppHeader } from '../components/AppHeader';
import { ApiService } from '../config/apiConfig';
import { useApp } from '../context/AppContext';

export default function DashboardScreen({ navigation }: any) {
  const { branch, module } = useApp();
  const [totals, setTotals] = useState<any>(null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const today = new Date().toISOString().split('T')[0];
    setLoading(true);
    ApiService.getDashboardTotals(branch, `${today} 00:00:00`, `${today} 23:59:59`)
      .then((res) => setTotals(res.data))
      .catch(() => setTotals(null))
      .finally(() => setLoading(false));
  }, [branch, module]);

  return (
    <View style={styles.container}>
      <AppHeader title="Dashboard" onCartPress={() => navigation.navigate('Cart')} />
      <ScrollView contentContainerStyle={styles.body}>
        {loading ? (
          <ActivityIndicator size="large" color="#ea580c" style={{ marginTop: 20 }} />
        ) : (
          <View style={styles.grid}>
            <View style={styles.statCard}>
              <Text style={styles.statLabel}>Today Sales</Text>
              <Text style={styles.statValue}>₹{totals?.total_sales ?? 0}</Text>
            </View>
            <View style={styles.statCard}>
              <Text style={styles.statLabel}>Receipts</Text>
              <Text style={styles.statValue}>₹{totals?.total_payment_credit ?? 0}</Text>
            </View>
          </View>
        )}

        <Text style={styles.sectionTitle}>Quick Actions</Text>
        <TouchableOpacity style={styles.actionBtn} onPress={() => navigation.navigate('Menu')}>
          <Text style={styles.actionText}>Browse Category Menu</Text>
        </TouchableOpacity>
        <TouchableOpacity style={styles.actionBtn} onPress={() => navigation.navigate('MyOrders')}>
          <Text style={styles.actionText}>View My Orders</Text>
        </TouchableOpacity>
        <TouchableOpacity style={styles.actionBtn} onPress={() => navigation.navigate('Profile')}>
          <Text style={styles.actionText}>Switch Branch / Module</Text>
        </TouchableOpacity>
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: '#f8fafc' },
  body: { padding: 16 },
  grid: { flexDirection: 'row', gap: 12, marginBottom: 20 },
  statCard: {
    flex: 1,
    backgroundColor: '#fff',
    padding: 16,
    borderRadius: 12,
    borderWidth: 1,
    borderColor: '#e2e8f0',
  },
  statLabel: { fontSize: 13, color: '#64748b' },
  statValue: { fontSize: 22, fontWeight: '800', color: '#0f172a', marginTop: 6 },
  sectionTitle: { fontSize: 16, fontWeight: '700', color: '#0f172a', marginBottom: 10 },
  actionBtn: {
    backgroundColor: '#fff',
    padding: 16,
    borderRadius: 12,
    marginBottom: 10,
    borderWidth: 1,
    borderColor: '#e2e8f0',
  },
  actionText: { fontSize: 15, fontWeight: '600', color: '#ea580c' },
});
