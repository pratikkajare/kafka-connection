import { Injectable, Inject } from '@nestjs/common';
import { CreateOrderDto } from './dto/create-order.dto';
import { KafkaProducerService } from './kafka/kafka-producer.service';

@Injectable()
export class OrderService {
  private orders = new Map<string, any>();

  constructor(@Inject('KAFKA_PRODUCER') private kafkaProducer: KafkaProducerService) {}

  async createOrder(createOrderDto: CreateOrderDto) {
    const order = {
      id: `order-${Date.now()}`,
      ...createOrderDto,
      status: 'PENDING',
      createdAt: new Date().toISOString(),
    };

    // Store order locally
    this.orders.set(order.id, order);

    // Publish order created event to Kafka
    await this.kafkaProducer.send('order.created', {
      orderId: order.id,
      userId: createOrderDto.userId,
      amount: createOrderDto.amount,
      items: createOrderDto.items,
      timestamp: new Date().toISOString(),
    });

    console.log(`📤 Order Service: Published order.created event for order ${order.id}`);

    return order;
  }

  async getOrder(id: string) {
    return this.orders.get(id) || { message: 'Order not found' };
  }

  // This method will be called when payment is processed
  async updateOrderStatus(orderId: string, status: string) {
    const order = this.orders.get(orderId);
    if (order) {
      order.status = status;
      this.orders.set(orderId, order);
      console.log(`✅ Order Service: Updated order ${orderId} status to ${status}`);
    }
  }
}
