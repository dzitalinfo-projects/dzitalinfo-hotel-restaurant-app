import React, { createContext, useContext, useState } from 'react';
import AsyncStorage from '@react-native-async-storage/async-storage';

export type ModuleType = 'rest' | 'hotel';

export interface CartItem {
  id: string;
  item_name: string;
  group_name: string;
  item_price: number;
  item_qty: number;
  remark_prod?: string;
}

interface AppContextType {
  user: any;
  setUser: (u: any) => void;
  module: ModuleType;
  setModule: (m: ModuleType) => Promise<void>;
  branch: string;
  setBranch: (b: string) => void;
  cart: CartItem[];
  addToCart: (item: any) => void;
  updateQty: (itemName: string, delta: number) => void;
  updateRemark: (itemName: string, remark: string) => void;
  clearCart: () => void;
  cartCount: number;
  cartTotal: number;
  logout: () => Promise<void>;
}

const AppContext = createContext<AppContextType | null>(null);

export const AppProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [user, setUser] = useState<any>(null);
  const [module, setModuleState] = useState<ModuleType>('rest');
  const [branch, setBranch] = useState<string>('Main Branch');
  const [cart, setCart] = useState<CartItem[]>([]);

  const setModule = async (m: ModuleType) => {
    setModuleState(m);
    await AsyncStorage.setItem('app_module', m);
  };

  const addToCart = (item: any) => {
    const price = parseFloat(item.item_price || 0);
    setCart((prev) => {
      const existing = prev.find((c) => c.item_name === item.item_name);
      if (existing) {
        return prev.map((c) =>
          c.item_name === item.item_name ? { ...c, item_qty: c.item_qty + 1 } : c
        );
      }
      return [
        ...prev,
        {
          id: String(item.id || item.item_name),
          item_name: item.item_name,
          group_name: item.group || item.group_name || 'General',
          item_price: price,
          item_qty: 1,
          remark_prod: '',
        },
      ];
    });
  };

  const updateQty = (itemName: string, delta: number) => {
    setCart((prev) =>
      prev
        .map((c) => (c.item_name === itemName ? { ...c, item_qty: c.item_qty + delta } : c))
        .filter((c) => c.item_qty > 0)
    );
  };

  const updateRemark = (itemName: string, remark: string) => {
    setCart((prev) =>
      prev.map((c) => (c.item_name === itemName ? { ...c, remark_prod: remark } : c))
    );
  };

  const clearCart = () => setCart([]);

  const logout = async () => {
    setUser(null);
    setCart([]);
    await AsyncStorage.removeItem('app_user');
  };

  const cartCount = cart.reduce((sum, c) => sum + c.item_qty, 0);
  const cartTotal = cart.reduce((sum, c) => sum + c.item_price * c.item_qty, 0);

  return (
    <AppContext.Provider
      value={{
        user,
        setUser,
        module,
        setModule,
        branch,
        setBranch,
        cart,
        addToCart,
        updateQty,
        updateRemark,
        clearCart,
        cartCount,
        cartTotal,
        logout,
      }}
    >
      {children}
    </AppContext.Provider>
  );
};

export const useApp = () => {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useApp must be used inside AppProvider');
  return ctx;
};
