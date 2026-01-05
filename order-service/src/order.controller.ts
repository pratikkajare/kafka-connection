import { Controller, Post, Body, Get, Param } from '@nestjs/common';
import { EventPattern, Payload } from '@nestjs/microservices';
import { OrderService } from './order.service';
import { CreateOrderDto } from './dto/create-order.dto';

@Controller('orders')
export class OrderController {
  constructor(private readonly orderService: OrderService) {}

  // REST API endpoints
  @Post()
  async createOrder(@Body() createOrderDto: CreateOrderDto) {
    return this.orderService.createOrder(createOrderDto);
  }

  @Get(':id')
  async getOrder(@Param('id') id: string) {
    return this.orderService.getOrder(id);
  }

  // Kafka event handler - listens to payment.processed events
  @EventPattern('payment.processed')
  async handlePaymentProcessed(@Payload() data: any) {
    console.log('📥 Order Service: Received payment.processed event', data);
    await this.orderService.updateOrderStatus(
      data.orderId,
      data.status === 'SUCCESS' ? 'PAID' : 'PAYMENT_FAILED',
    );
  }
}
