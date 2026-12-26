import React from 'react';
import { View, Text, TouchableOpacity, StyleSheet } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { useApp } from '../context/AppContext';

export default function ServiceSelectScreen({ navigation }: any) {
  const { setModule } = useApp();

  const choose = async (mod: 'rest' | 'hotel') => {
    await setModule(mod);
    navigation.replace('MainTabs');
  };

  return (
    <View style={styles.container}>
      <Text style={styles.heading}>Select Service</Text>
      <Text style={styles.sub}>Choose the module you want to open</Text>

      <TouchableOpacity style={styles.card} onPress={() => choose('rest')}>
        <Ionicons name="restaurant" size={40} color="#ea580c" />
        <View style={styles.cardBody}>
          <Text style={styles.cardTitle}>Restaurant</Text>
          <Text style={styles.cardDesc}>Categories, Menu, KOT & Orders (module=rest)</Text>
        </View>
      </TouchableOpacity>

      <TouchableOpacity style={styles.card} onPress={() => choose('hotel')}>
        <Ionicons name="bed" size={40} color="#0284c7" />
        <View style={styles.cardBody}>
          <Text style={styles.cardTitle}>Hotel</Text>
          <Text style={styles.cardDesc}>Rooms, Bookings & Room Service (module=hotel)</Text>
        </View>
      </TouchableOpacity>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, justifyContent: 'center', padding: 24, backgroundColor: '#f8fafc' },
  heading: { fontSize: 26, fontWeight: '800', color: '#0f172a', textAlign: 'center' },
  sub: { fontSize: 14, color: '#64748b', textAlign: 'center', marginBottom: 28 },
  card: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: '#fff',
    padding: 20,
    borderRadius: 14,
    marginBottom: 16,
    elevation: 2,
    borderWidth: 1,
    borderColor: '#e2e8f0',
  },
  cardBody: { marginLeft: 16, flex: 1 },
  cardTitle: { fontSize: 19, fontWeight: '700', color: '#0f172a' },
  cardDesc: { fontSize: 13, color: '#64748b', marginTop: 4 },
});
