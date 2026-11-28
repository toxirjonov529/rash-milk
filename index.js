
const { Telegraf, Markup } = require('telegraf');
const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

const bot = new Telegraf(process.env.BOT_TOKEN);

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SECRET_KEY
);
// 2. /start buyrug'i
bot.start((ctx) => {
  try {
    ctx.reply(
      'Assalomu alaykum! Rash Milk platformasining botiga xush kelibsiz. 🥛\n\n' +
      'Obunani faollashtirish uchun quyidagi tugmani bosing:',
      Markup.inlineKeyboard([
        [Markup.button.callback('💳 Obuna sotib olish (30 kun)', 'buy_subscription')]
      ])
    );
  } catch (err) {
    console.log("Start xatoligi:", err);
  }
});

// 3. Obuna tugmasi bosilganda bazaga yozish
bot.action('buy_subscription', async (ctx) => {
  try {
    const userId = ctx.from.id.toString();
    const newExpiryDate = new Date();
    newExpiryDate.setDate(newExpiryDate.getDate() + 30); // 30 kunga qo'shish

    // Supabase bazasiga yozish
    const { error } = await supabase
      .from('subscriptions')
      .upsert({ 
        user_id: userId, 
        status: 'active', 
        expires_at: newExpiryDate.toISOString() 
      }, { onConflict: ['user_id'] });

    if (!error) {
      await ctx.reply('Tabriklaymiz! Test to\'lov muvaffaqiyatli otdi va obunangiz 30 kunga faollashtirildi! 🎉');
    } else {
      console.log("Supabase xatoligi:", error);
      await ctx.reply('Bazaga yozishda xatolik yuz berdi.');
    }
  } catch (err) {
    console.log("Xatolik:", err);
    await ctx.reply('Xatolik yuz berdi.');
  }
});

// 4. Xatoliklarni ushlab qolish
bot.catch((err, ctx) => {
  console.log(`Botda xatolik yuz berdi (${ctx.updateType}):`, err);
});

bot.launch();
console.log("Bot barqaror ishga tushdi!");

// Tugma bosilganda to'lov menyusini chiqarish
// bot.action('buy_subscription', async (ctx) => {
//   try {
//     await ctx.replyWithInvoice({
//       title: 'Rash Milk Obunasi',
//       description: 'Rash Milk platformasiga 30 kunlik premium obuna',
//       payload: 'monthly_subscription',
//       provider_token: '371317598:TEST:17459', // Telegram rasmiy test tokeni
//       currency: 'UZS',
//       prices: [
//         { label: '30 kunlik obuna', amount: 5000000 } // 50,000 UZS (tiqinda)
//       ],
//       start_parameter: 'get_access',
//       need_shipping_address: false,
//       is_flexible: false
//     });
//   } catch (err) {
//     console.log("Invoice xatoligi tafsiloti:", err);
//     await ctx.reply('To\'lov oynasini ochishda xatolik yuz berdi. Iltimos, keyinroq urinib ko\'ring.');
//   }
// });


// To'lov muvaffaqiyatli o'tganda
bot.on('successful_payment', async (ctx) => {
  try {
    const userId = ctx.from.id.toString();
    const newExpiryDate = new Date();
    newExpiryDate.setDate(newExpiryDate.getDate() + 30);

    const { error } = await supabase
      .from('subscriptions')
      .upsert({ 
        user_id: userId, 
        status: 'active', 
        expires_at: newExpiryDate.toISOString() 
      }, { onConflict: ['user_id'] });

    if (!error) {
      await ctx.reply('Tabriklaymiz! Obunangiz muvaffaqiyatli 30 kunga uzaytirildi. 🎉');
    } else {
      await ctx.reply('Bazaga yozishda xatolik yuz berdi.');
    }
  } catch (err) {
    console.log("To'lovni saqlash xatoligi:", err);
  }
});

// MUHIM: Bot kutilmaganda o'chib qolmasligi uchun xatoliklarni ushlab qolish
bot.catch((err, ctx) => {
  console.log(`Botda xatolik yuz berdi (${ctx.updateType}):`, err);
});
bot.launch()
  .then(() => console.log('Rash Milk bot ishga tushdi!'))
  .catch(err => console.error('Bot xatosi:', err));

process.once('SIGINT', () => bot.stop('SIGINT'));
process.once('SIGTERM', () => bot.stop('SIGTERM'));