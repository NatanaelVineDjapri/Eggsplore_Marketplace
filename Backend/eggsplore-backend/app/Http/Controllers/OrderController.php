<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Rating;

class OrderController extends Controller
{
    /** Status DB yang dikelompokkan untuk tiap tab di aplikasi. */
    private const GROUPS = [
        'process' => ['pending', 'paid', 'on_process'],
        'sent' => ['sent', 'delivered'],
        'completed' => ['completed'],
        'canceled' => ['canceled'],
    ];

    /** GET /orders?group=process|sent|completed|canceled */
    public function index(Request $request)
    {
        $query = Order::with('items.product:id,image')
            ->where('user_id', auth()->id())
            ->latest();

        $group = $request->query('group');
        if ($group && isset(self::GROUPS[$group])) {
            $query->whereIn('status', self::GROUPS[$group]);
        }

        $orders = $query->get();
        $reviewed = $this->reviewedMap($orders);

        return response()->json([
            'data' => $orders->map(fn ($o) => $this->format($o, $reviewed))->values(),
        ]);
    }

    /** GET /orders/{id} */
    public function show($id)
    {
        $order = $this->ownedOrder($id);
        $reviewed = $this->reviewedMap(collect([$order]));

        return response()->json(['data' => $this->format($order, $reviewed)]);
    }

    /** POST /orders/{id}/cancel - hanya saat belum dikirim; saldo dikembalikan. */
    public function cancel($id)
    {
        $order = $this->ownedOrder($id);

        if (!in_array($order->status, ['pending', 'paid', 'on_process'])) {
            return response()->json(['message' => 'Pesanan yang sudah dikirim tidak bisa dibatalkan.'], 422);
        }

        DB::transaction(function () use ($order) {
            if ($order->payment_method !== 'COD' && $order->status !== 'pending') {
                auth()->user()->increment('balance', $order->total_amount);
            }
            $order->update(['status' => 'canceled']);
        });

        return response()->json([
            'message' => 'Pesanan dibatalkan.',
            'data' => $this->format($order->fresh('items.product:id,image'), []),
        ]);
    }

    /** POST /orders/{id}/receive - pembeli konfirmasi pesanan diterima. */
    public function receive($id)
    {
        $order = $this->ownedOrder($id);

        if (!in_array($order->status, ['sent', 'delivered'])) {
            return response()->json(['message' => 'Pesanan belum dikirim.'], 422);
        }

        $order->update(['status' => 'completed']);

        return response()->json([
            'message' => 'Pesanan selesai. Jangan lupa beri ulasan!',
            'data' => $this->format($order->fresh('items.product:id,image'), []),
        ]);
    }

    /**
     * POST /orders/{id}/advance - SIMULASI penjual/kurir (hanya env local):
     * pending/paid -> on_process -> sent -> delivered.
     */
    public function advance($id)
    {
        if (!app()->environment('local')) {
            return response()->json(['message' => 'Tidak tersedia.'], 403);
        }

        $order = $this->ownedOrder($id);
        $next = [
            'pending' => 'on_process',
            'paid' => 'on_process',
            'on_process' => 'sent',
            'sent' => 'delivered',
        ][$order->status] ?? null;

        if (!$next) {
            return response()->json(['message' => 'Status tidak bisa dimajukan.'], 422);
        }

        $order->update(['status' => $next]);

        return response()->json([
            'message' => 'Status diperbarui.',
            'data' => $this->format($order->fresh('items.product:id,image'), []),
        ]);
    }

    /** POST /order-items/{id}/review  {rating 1-5, ulasan?} */
    public function review(Request $request, $itemId)
    {
        $data = $request->validate([
            'rating' => 'required|integer|min:1|max:5',
            'ulasan' => 'nullable|string|max:1000',
        ]);

        $item = OrderItem::with('order')->findOrFail($itemId);

        if ($item->order->user_id !== auth()->id()) {
            return response()->json(['message' => 'Item pesanan tidak ditemukan.'], 404);
        }
        if ($item->order->status !== 'completed') {
            return response()->json(['message' => 'Selesaikan pesanan dulu sebelum mengulas.'], 403);
        }
        if (!$item->product_id) {
            return response()->json(['message' => 'Produk sudah tidak tersedia.'], 422);
        }
        if (Rating::where('order_item_id', $item->id)->exists()) {
            return response()->json(['message' => 'Item ini sudah diulas.'], 403);
        }

        $rating = Rating::create([
            'order_item_id' => $item->id,
            'product_id' => $item->product_id,
            'user_id' => auth()->id(),
            'rating' => $data['rating'],
            'ulasan' => $data['ulasan'] ?? null,
        ]);

        return response()->json(['message' => 'Ulasan berhasil disimpan.', 'rating' => $rating], 201);
    }

    /** GET /orders/summary - jumlah pesanan per tab untuk halaman profil. */
    public function summary()
    {
        $orders = Order::with('items')->where('user_id', auth()->id())->get();
        $reviewed = $this->reviewedMap($orders);

        $toReview = 0;
        foreach ($orders->where('status', 'completed') as $o) {
            foreach ($o->items as $i) {
                if (!isset($reviewed[$i->id])) $toReview++;
            }
        }

        return response()->json([
            'all' => $orders->count(),
            'process' => $orders->whereIn('status', self::GROUPS['process'])->count(),
            'sent' => $orders->whereIn('status', self::GROUPS['sent'])->count(),
            'to_review' => $toReview,
        ]);
    }

    // ------------------------------------------------------------------

    private function ownedOrder($id): Order
    {
        return Order::with('items.product:id,image')
            ->where('user_id', auth()->id())
            ->findOrFail($id);
    }

    /** order_item_id => Rating untuk item pada kumpulan order ini. */
    private function reviewedMap($orders): array
    {
        $ids = $orders->flatMap(fn ($o) => $o->items->pluck('id'))->all();
        if (!$ids) return [];

        return Rating::whereIn('order_item_id', $ids)->get()->keyBy('order_item_id')->all();
    }

    private function format(Order $o, array $reviewed): array
    {
        return [
            'id' => $o->id,
            'user_id' => $o->user_id,
            'status' => $o->status,
            'payment_method' => $o->payment_method,
            'items_subtotal' => (float) $o->items_subtotal,
            'shipping_fee' => (float) $o->shipping_fee,
            'service_fee' => (float) $o->service_fee,
            'total_amount' => (float) $o->total_amount,
            'shipping_address' => $o->shipping_address,
            'receiver_name' => $o->receiver_name,
            'receiver_phone' => $o->receiver_phone,
            'created_at' => $o->created_at?->toIso8601String(),
            'updated_at' => $o->updated_at?->toIso8601String(),
            'items' => $o->items->map(function ($i) use ($reviewed) {
                $img = $i->product?->image;
                if ($img && !str_starts_with($img, 'http')) $img = asset($img);
                $r = $reviewed[$i->id] ?? null;

                return [
                    'id' => $i->id,
                    'order_id' => $i->order_id,
                    'product_id' => $i->product_id,
                    'product_name' => $i->product_name,
                    'shop_name' => $i->shop_name,
                    'price_at_purchase' => (float) $i->price_at_purchase,
                    'quantity' => $i->quantity,
                    'product_image' => $img,
                    'review' => $r ? [
                        'rating' => $r->rating,
                        'ulasan' => $r->ulasan,
                        'created_at' => $r->created_at?->toIso8601String(),
                    ] : null,
                ];
            })->values(),
        ];
    }
}
