import React, { useEffect, useState } from 'react';
import {
  View, Text, StyleSheet, FlatList, TouchableOpacity, ScrollView, ActivityIndicator,
} from 'react-native';
import { AppHeader } from '../components/AppHeader';
import { ApiService } from '../config/apiConfig';
import { useApp } from '../context/AppContext';

export default function MenuScreen({ navigation }: any) {
  const { branch, addToCart, cart, updateQty } = useApp();
  const [groups, setGroups] = useState<any[]>([]);
  const [items, setItems] = useState<any[]>([]);
  const [selectedGroup, setSelectedGroup] = useState('All');
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    setLoading(true);
    Promise.all([ApiService.getGroups(branch), ApiService.getItems(branch)])
      .then(([gRes, iRes]) => {
        setGroups(Array.isArray(gRes.data) ? gRes.data : []);
        setItems(Array.isArray(iRes.data) ? iRes.data : []);
      })
      .finally(() => setLoading(false));
  }, [branch]);

  const filteredItems =
    selectedGroup === 'All'
      ? items
      : items.filter((i) => i.group === selectedGroup || i.group_name === selectedGroup);

  const getQty = (name: string) => cart.find((c) => c.item_name === name)?.item_qty || 0;

  return (
    <View style={styles.container}>
      <AppHeader title="Menu" onCartPress={() => navigation.navigate('Cart')} />

      <View style={styles.chipsWrap}>
        <ScrollView horizontal showsHorizontalScrollIndicator={false}>
          {['All', ...groups.map((g) => g.item_name)].map((cat) => (
            <TouchableOpacity
              key={cat}
              style={[styles.chip, selectedGroup === cat && styles.chipActive]}
              onPress={() => setSelectedGroup(cat)}
            >
              <Text style={[styles.chipText, selectedGroup === cat && styles.chipTextActive]}>
                {cat}
              </Text>
            </TouchableOpacity>
          ))}
        </ScrollView>
      </View>

      {loading ? (
        <ActivityIndicator size="large" color="#ea580c" style={{ marginTop: 30 }} />
      ) : (
        <FlatList
          data={filteredItems}
          keyExtractor={(item, idx) => String(item.id || idx)}
          contentContainerStyle={{ padding: 14 }}
          ListEmptyComponent={<Text style={styles.empty}>No items found for this branch.</Text>}
          renderItem={({ item }) => {
            const qty = getQty(item.item_name);
            return (
              <View style={styles.itemCard}>
                <View style={{ flex: 1 }}>
                  <Text style={styles.itemName}>{item.item_name}</Text>
                  <Text style={styles.itemGroup}>{item.group || 'General'}</Text>
                  <Text style={styles.itemPrice}>₹{item.item_price}</Text>
                </View>
                {qty === 0 ? (
                  <TouchableOpacity style={styles.addBtn} onPress={() => addToCart(item)}>
                    <Text style={styles.addBtnText}>+ Add</Text>
                  </TouchableOpacity>
                ) : (
                  <View style={styles.stepper}>
                    <TouchableOpacity onPress={() => updateQty(item.item_name, -1)}>
                      <Text style={styles.stepBtn}>−</Text>
                    </TouchableOpacity>
                    <Text style={styles.stepQty}>{qty}</Text>
                    <TouchableOpacity onPress={() => updateQty(item.item_name, 1)}>
                      <Text style={styles.stepBtn}>+</Text>
                    </TouchableOpacity>
                  </View>
                )}
              </View>
            );
          }}
        />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: '#f8fafc' },
  chipsWrap: { paddingVertical: 10, paddingHorizontal: 12, backgroundColor: '#fff' },
  chip: {
    paddingHorizontal: 14,
    paddingVertical: 7,
    borderRadius: 20,
    backgroundColor: '#e2e8f0',
    marginRight: 8,
  },
  chipActive: { backgroundColor: '#ea580c' },
  chipText: { color: '#334155', fontWeight: '600', fontSize: 13 },
  chipTextActive: { color: '#fff' },
  itemCard: {
    backgroundColor: '#fff',
    borderRadius: 12,
    padding: 14,
    marginBottom: 10,
    flexDirection: 'row',
    alignItems: 'center',
    borderWidth: 1,
    borderColor: '#e2e8f0',
  },
  itemName: { fontSize: 15, fontWeight: '700', color: '#0f172a' },
  itemGroup: { fontSize: 12, color: '#64748b', marginTop: 2 },
  itemPrice: { fontSize: 15, fontWeight: '700', color: '#ea580c', marginTop: 6 },
  addBtn: {
    backgroundColor: '#ea580c',
    paddingHorizontal: 16,
    paddingVertical: 8,
    borderRadius: 8,
  },
  addBtnText: { color: '#fff', fontWeight: '700' },
  stepper: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: '#fff7ed',
    borderWidth: 1,
    borderColor: '#ea580c',
    borderRadius: 8,
    paddingHorizontal: 8,
    paddingVertical: 4,
  },
  stepBtn: { fontSize: 18, fontWeight: '700', color: '#ea580c', paddingHorizontal: 8 },
  stepQty: { fontSize: 15, fontWeight: '700', color: '#0f172a', minWidth: 20, textAlign: 'center' },
  empty: { textAlign: 'center', marginTop: 40, color: '#64748b' },
});
