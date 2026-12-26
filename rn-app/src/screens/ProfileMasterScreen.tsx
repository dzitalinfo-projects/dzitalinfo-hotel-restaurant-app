import React, { useEffect, useState } from 'react';
import { View, Text, StyleSheet, TouchableOpacity, ScrollView } from 'react-native';
import { AppHeader } from '../components/AppHeader';
import { ApiService } from '../config/apiConfig';
import { useApp } from '../context/AppContext';

export default function ProfileMasterScreen({ navigation }: any) {
  const { user, branch, setBranch, module, setModule, logout } = useApp();
  const [branches, setBranches] = useState<any[]>([]);

  useEffect(() => {
    ApiService.getBranches()
      .then((res) => setBranches(Array.isArray(res.data) ? res.data : []))
      .catch(() => setBranches([]));
  }, []);

  const handleLogout = async () => {
    await logout();
    navigation.replace('Login');
  };

  return (
    <View style={styles.container}>
      <AppHeader title="Profile & Master Data" onCartPress={() => navigation.navigate('Cart')} />
      <ScrollView contentContainerStyle={{ padding: 16 }}>
        <View style={styles.card}>
          <Text style={styles.label}>Logged in as</Text>
          <Text style={styles.value}>{user?.login_name || 'Guest'}</Text>
        </View>

        <View style={styles.card}>
          <Text style={styles.label}>Active Module</Text>
          <View style={styles.row}>
            <TouchableOpacity
              style={[styles.pill, module === 'rest' && styles.pillActive]}
              onPress={() => setModule('rest')}
            >
              <Text style={[styles.pillText, module === 'rest' && styles.pillTextActive]}>
                Restaurant
              </Text>
            </TouchableOpacity>
            <TouchableOpacity
              style={[styles.pill, module === 'hotel' && styles.pillActive]}
              onPress={() => setModule('hotel')}
            >
              <Text style={[styles.pillText, module === 'hotel' && styles.pillTextActive]}>
                Hotel
              </Text>
            </TouchableOpacity>
          </View>
        </View>

        <View style={styles.card}>
          <Text style={styles.label}>Select Branch</Text>
          {branches.map((b) => (
            <TouchableOpacity
              key={b.id || b.name}
              style={[styles.branchItem, branch === b.name && styles.branchActive]}
              onPress={() => setBranch(b.name)}
            >
              <Text style={styles.branchText}>{b.name}</Text>
            </TouchableOpacity>
          ))}
        </View>

        <TouchableOpacity style={styles.logoutBtn} onPress={handleLogout}>
          <Text style={styles.logoutText}>Logout</Text>
        </TouchableOpacity>
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: '#f8fafc' },
  card: {
    backgroundColor: '#fff',
    borderRadius: 12,
    padding: 16,
    marginBottom: 14,
    borderWidth: 1,
    borderColor: '#e2e8f0',
  },
  label: { fontSize: 13, color: '#64748b', marginBottom: 6 },
  value: { fontSize: 17, fontWeight: '700', color: '#0f172a' },
  row: { flexDirection: 'row', gap: 10 },
  pill: {
    flex: 1,
    paddingVertical: 10,
    borderRadius: 8,
    backgroundColor: '#e2e8f0',
    alignItems: 'center',
  },
  pillActive: { backgroundColor: '#ea580c' },
  pillText: { fontWeight: '600', color: '#334155' },
  pillTextActive: { color: '#fff' },
  branchItem: { paddingVertical: 10, paddingHorizontal: 12, borderRadius: 8, marginTop: 6, backgroundColor: '#f1f5f9' },
  branchActive: { backgroundColor: '#fed7aa' },
  branchText: { fontWeight: '600', color: '#0f172a' },
  logoutBtn: {
    backgroundColor: '#dc2626',
    padding: 14,
    borderRadius: 10,
    alignItems: 'center',
    marginTop: 8,
  },
  logoutText: { color: '#fff', fontWeight: '700', fontSize: 16 },
});
